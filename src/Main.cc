// SPDX-License-Identifier: BSD-3-Clause
// Copyright (c) 2019-2025, The OpenROAD Authors

#include <stdlib.h>  // NOLINT(modernize-deprecated-headers): for setenv()
#include <strings.h>

#include <array>
#include <charconv>
#include <climits>
#include <clocale>
#include <csignal>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <iostream>
#include <memory>
#include <string>
#include <system_error>

#include "boost/stacktrace/stacktrace.hpp"
#include "tcl.h"
#ifdef ENABLE_PYTHON3
#define PY_SSIZE_T_CLEAN
#include "Python.h"
#endif

#ifdef ENABLE_TCLX
#include <tclExtend.h>
#endif

#include "cut/abc_init.h"
#include "gui/gui.h"
#include "ord/Design.h"
#include "ord/InitOpenRoad.hh"
#include "ord/OpenRoad.hh"
#include "ord/Tech.h"
#include "sta/StaMain.hh"
#include "sta/StringUtil.hh"
#include "utl/Logger.h"
#include "utl/decode.h"
#include "web/web.h"

#ifdef BAZEL_CURRENT_REPOSITORY
#include "bazel/tcl_library_init.h"
#endif

#include "tcl_readline_setup.h"

using sta::findCmdLineFlag;
using sta::findCmdLineKey;
using sta::sourceTclFile;
using sta::stringEq;
using std::string;

#ifdef ENABLE_PYTHON3

#define FOREACH_TOOL_WITHOUT_OPENROAD(X) \
  X(ifp)                                 \
  X(utl)                                 \
  X(ant)                                 \
  X(grt)                                 \
  X(gpl)                                 \
  X(dpl)                                 \
  X(exa)                                 \
  X(web)                                 \
  X(ppl)                                 \
  X(tap)                                 \
  X(cts)                                 \
  X(drt)                                 \
  X(fin)                                 \
  X(par)                                 \
  X(rcx)                                 \
  X(rmp)                                 \
  X(cgt)                                 \
  X(stt)                                 \
  X(psm)                                 \
  X(pdn)                                 \
  X(rsz)                                 \
  X(odb)                                 \
  X(ord)

#define FOREACH_TOOL(X) FOREACH_TOOL_WITHOUT_OPENROAD(X)

extern "C" {
#define X(name) extern PyObject* PyInit__##name##_py();
FOREACH_TOOL(X)
#undef X
}
#endif

int cmd_argc;
char** cmd_argv;
static const char* log_filename = nullptr;
static const char* metrics_filename = nullptr;
static const char* read_odb_filename = nullptr;
static bool no_settings = false;
static bool minimize = false;
static bool web_enabled = false;
static const char* web_port_arg = nullptr;

static const char* init_filename = ".openroad";

static void showUsage(const char* prog, const char* init_filename);
static void showSplash();

#ifdef ENABLE_PYTHON3
static Tcl_Interp* python_tcl_interp = nullptr;

#if PY_VERSION_HEX >= 0x03080000
static void initPython(int argc, char* argv[], const bool exit_after_cmd_file);
#else
static void initPython();
#endif

static PyObject* tclEvalFromPython(PyObject* /* self */, PyObject* args)
{
  const char* cmd = nullptr;
  if (!PyArg_ParseTuple(args, "s", &cmd)) {
    return nullptr;
  }
  if (python_tcl_interp == nullptr) {
    PyErr_SetString(PyExc_RuntimeError, "OpenROAD Tcl interpreter is not set");
    return nullptr;
  }
  const int result = Tcl_Eval(python_tcl_interp, cmd);
  const char* tcl_result = Tcl_GetStringResult(python_tcl_interp);
  if (result != TCL_OK) {
    PyErr_SetString(PyExc_RuntimeError, tcl_result);
    return nullptr;
  }
  return PyUnicode_FromString(tcl_result);
}

class ScopedPythonGil
{
 public:
  ScopedPythonGil() : state_(PyGILState_Ensure()) {}
  ~ScopedPythonGil() { PyGILState_Release(state_); }

 private:
  PyGILState_STATE state_;
};

static std::string pythonErrorString()
{
  PyObject* type = nullptr;
  PyObject* value = nullptr;
  PyObject* traceback = nullptr;
  PyErr_Fetch(&type, &value, &traceback);
  PyErr_NormalizeException(&type, &value, &traceback);
  PyObject* value_str = value ? PyObject_Str(value) : nullptr;
  const char* value_chars = value_str ? PyUnicode_AsUTF8(value_str) : nullptr;
  std::string message = value_chars ? value_chars : "Python error";
  Py_XDECREF(value_str);
  Py_XDECREF(type);
  Py_XDECREF(value);
  Py_XDECREF(traceback);
  return message;
}

static int ensurePythonForTcl(Tcl_Interp* interp)
{
  python_tcl_interp = interp;
  if (!Py_IsInitialized()) {
#if PY_VERSION_HEX >= 0x03080000
    initPython(cmd_argc, cmd_argv, false);
#else
    initPython();
#endif
  }
  ScopedPythonGil gil;
  PyObject* main_module = PyImport_AddModule("__main__");
  if (main_module == nullptr) {
    Tcl_SetResult(interp,
                  const_cast<char*>("Unable to import Python __main__ module"),
                  TCL_STATIC);
    return TCL_ERROR;
  }
  PyObject* globals = PyModule_GetDict(main_module);
  if (globals == nullptr) {
    const std::string error = pythonErrorString();
    Tcl_SetResult(interp, const_cast<char*>(error.c_str()), TCL_VOLATILE);
    return TCL_ERROR;
  }
  static PyMethodDef tcl_method = {
      "tcl",
      tclEvalFromPython,
      METH_VARARGS,
      "Evaluate a Tcl command in the current OpenROAD interpreter.",
  };
  if (!PyDict_GetItemString(globals, "tcl")) {
    PyObject* tcl_func = PyCFunction_NewEx(&tcl_method, nullptr, nullptr);
    if (tcl_func == nullptr) {
      const std::string error = pythonErrorString();
      Tcl_SetResult(interp, const_cast<char*>(error.c_str()), TCL_VOLATILE);
      return TCL_ERROR;
    }
    if (PyDict_SetItemString(globals, "tcl", tcl_func) != 0) {
      Py_DECREF(tcl_func);
      const std::string error = pythonErrorString();
      Tcl_SetResult(interp, const_cast<char*>(error.c_str()), TCL_VOLATILE);
      return TCL_ERROR;
    }
    Py_DECREF(tcl_func);
  }
  PyObject* result = PyRun_String(
      "import openroad as ord\n"
      "try:\n"
      "    design = ord.current_design_handle()\n"
      "    tech = design.getTech()\n"
      "except Exception:\n"
      "    design = None\n"
      "    tech = None\n",
      Py_file_input,
      globals,
      globals);
  if (result == nullptr) {
    const std::string error = pythonErrorString();
    Tcl_SetResult(interp, const_cast<char*>(error.c_str()), TCL_VOLATILE);
    return TCL_ERROR;
  }
  Py_DECREF(result);
  return TCL_OK;
}

static int pythonTclCmd(ClientData /* clientData */,
                        Tcl_Interp* interp,
                        int argc,
                        const char* argv[])
{
  if (argc != 2) {
    Tcl_SetResult(interp,
                  const_cast<char*>("usage: python {python_code}"),
                  TCL_STATIC);
    return TCL_ERROR;
  }
  if (ensurePythonForTcl(interp) != TCL_OK) {
    return TCL_ERROR;
  }
  ScopedPythonGil gil;
  PyObject* main_module = PyImport_AddModule("__main__");
  if (main_module == nullptr) {
    Tcl_SetResult(interp,
                  const_cast<char*>("Unable to import Python __main__ module"),
                  TCL_STATIC);
    return TCL_ERROR;
  }
  PyObject* globals = PyModule_GetDict(main_module);
  if (globals == nullptr) {
    const std::string error = pythonErrorString();
    Tcl_SetResult(interp, const_cast<char*>(error.c_str()), TCL_VOLATILE);
    return TCL_ERROR;
  }

  PyObject* sys_module = PyImport_ImportModule("sys");
  PyObject* io_module = PyImport_ImportModule("io");
  PyObject* string_io_class
      = io_module ? PyObject_GetAttrString(io_module, "StringIO") : nullptr;
  PyObject* capture
      = string_io_class ? PyObject_CallObject(string_io_class, nullptr)
                        : nullptr;
  PyObject* old_stdout
      = sys_module ? PyObject_GetAttrString(sys_module, "stdout") : nullptr;
  PyObject* old_stderr
      = sys_module ? PyObject_GetAttrString(sys_module, "stderr") : nullptr;
  if (sys_module == nullptr || io_module == nullptr || string_io_class == nullptr
      || capture == nullptr || old_stdout == nullptr || old_stderr == nullptr
      || PyObject_SetAttrString(sys_module, "stdout", capture) != 0
      || PyObject_SetAttrString(sys_module, "stderr", capture) != 0) {
    const std::string error = pythonErrorString();
    Py_XDECREF(old_stderr);
    Py_XDECREF(old_stdout);
    Py_XDECREF(capture);
    Py_XDECREF(string_io_class);
    Py_XDECREF(io_module);
    Py_XDECREF(sys_module);
    Tcl_SetResult(interp, const_cast<char*>(error.c_str()), TCL_VOLATILE);
    return TCL_ERROR;
  }

  PyObject* result = PyRun_String(argv[1], Py_eval_input, globals, globals);
  const bool expression_mode = result != nullptr;
  if (result == nullptr && PyErr_ExceptionMatches(PyExc_SyntaxError)) {
    PyErr_Clear();
    result = PyRun_String(argv[1], Py_file_input, globals, globals);
  }
  PyObject_SetAttrString(sys_module, "stdout", old_stdout);
  PyObject_SetAttrString(sys_module, "stderr", old_stderr);
  if (result == nullptr) {
    const std::string error = pythonErrorString();
    Py_DECREF(old_stderr);
    Py_DECREF(old_stdout);
    Py_DECREF(capture);
    Py_DECREF(string_io_class);
    Py_DECREF(io_module);
    Py_DECREF(sys_module);
    Tcl_SetResult(interp, const_cast<char*>(error.c_str()), TCL_VOLATILE);
    return TCL_ERROR;
  }
  if (expression_mode && result != Py_None) {
    PyObject* repr = PyObject_Repr(result);
    if (repr == nullptr) {
      const std::string error = pythonErrorString();
      Py_DECREF(result);
      Py_DECREF(old_stderr);
      Py_DECREF(old_stdout);
      Py_DECREF(capture);
      Py_DECREF(string_io_class);
      Py_DECREF(io_module);
      Py_DECREF(sys_module);
      Tcl_SetResult(interp, const_cast<char*>(error.c_str()), TCL_VOLATILE);
      return TCL_ERROR;
    }
    const char* repr_chars = PyUnicode_AsUTF8(repr);
    if (repr_chars != nullptr) {
      PyObject* write_result = PyObject_CallMethod(capture, "write", "s", repr_chars);
      Py_XDECREF(write_result);
      write_result = PyObject_CallMethod(capture, "write", "s", "\n");
      Py_XDECREF(write_result);
    }
    Py_DECREF(repr);
  }
  Py_DECREF(result);
  PyObject* output = PyObject_CallMethod(capture, "getvalue", nullptr);
  if (output == nullptr) {
    const std::string error = pythonErrorString();
    Py_DECREF(old_stderr);
    Py_DECREF(old_stdout);
    Py_DECREF(capture);
    Py_DECREF(string_io_class);
    Py_DECREF(io_module);
    Py_DECREF(sys_module);
    Tcl_SetResult(interp, const_cast<char*>(error.c_str()), TCL_VOLATILE);
    return TCL_ERROR;
  }
  const char* output_chars = PyUnicode_AsUTF8(output);
  Tcl_SetResult(interp,
                const_cast<char*>(output_chars ? output_chars : ""),
                TCL_VOLATILE);
  Py_DECREF(output);
  Py_DECREF(old_stderr);
  Py_DECREF(old_stdout);
  Py_DECREF(capture);
  Py_DECREF(string_io_class);
  Py_DECREF(io_module);
  Py_DECREF(sys_module);
  return TCL_OK;
}

#define X(name)                                \
  namespace name {                             \
  extern const char* name##_py_python_inits[]; \
  }
FOREACH_TOOL(X)
#undef X
namespace ord {
extern const char* openroad_py_package_names[];
extern const char* openroad_py_package_sources[];
}

static void loadOpenRoadPythonFacade(PyObject* openroad_module)
{
  PyObject* path = PyList_New(0);
  if (path == nullptr || PyObject_SetAttrString(openroad_module, "__path__", path) != 0) {
    Py_XDECREF(path);
    PyErr_Print();
    fprintf(stderr, "Error: could not mark openroad as a Python package\n");
    exit(1);
  }
  Py_DECREF(path);

  PyObject* package = PyUnicode_FromString("openroad");
  if (package == nullptr
      || PyObject_SetAttrString(openroad_module, "__package__", package) != 0) {
    Py_XDECREF(package);
    PyErr_Print();
    fprintf(stderr, "Error: could not set openroad package name\n");
    exit(1);
  }
  Py_DECREF(package);

  for (int i = 0; ord::openroad_py_package_names[i] != nullptr; i++) {
    const char* module_name = ord::openroad_py_package_names[i];
    const std::string full_name = "openroad." + std::string(module_name);
    const std::string filename = full_name + ".py";
    std::string source
        = utl::base64_decode(ord::openroad_py_package_sources[i]);
    PyObject* code
        = Py_CompileString(source.c_str(), filename.c_str(), Py_file_input);
    if (code == nullptr) {
      PyErr_Print();
      fprintf(stderr, "Error: could not compile %s\n", filename.c_str());
      exit(1);
    }
    PyObject* module = PyImport_ExecCodeModule(full_name.c_str(), code);
    Py_DECREF(code);
    if (module == nullptr) {
      PyErr_Print();
      fprintf(stderr, "Error: could not add module %s\n", full_name.c_str());
      exit(1);
    }
    if (PyObject_SetAttrString(openroad_module, module_name, module) != 0) {
      Py_DECREF(module);
      PyErr_Print();
      fprintf(stderr, "Error: could not attach module %s\n", full_name.c_str());
      exit(1);
    }
    Py_DECREF(module);
  }

  PyObject* commands = PyImport_ImportModule("openroad.commands");
  if (commands == nullptr) {
    PyErr_Print();
    fprintf(stderr, "Error: could not import openroad.commands\n");
    exit(1);
  }
  PyObject* exported_names = PyObject_GetAttrString(commands, "__all__");
  if (exported_names == nullptr) {
    Py_DECREF(commands);
    PyErr_Print();
    fprintf(stderr, "Error: openroad.commands has no __all__\n");
    exit(1);
  }
  PyObject* iterator = PyObject_GetIter(exported_names);
  if (iterator == nullptr) {
    Py_DECREF(exported_names);
    Py_DECREF(commands);
    PyErr_Print();
    fprintf(stderr, "Error: openroad.commands.__all__ is not iterable\n");
    exit(1);
  }
  PyObject* name = nullptr;
  while ((name = PyIter_Next(iterator)) != nullptr) {
    const char* chars = PyUnicode_AsUTF8(name);
    if (chars == nullptr) {
      Py_DECREF(name);
      Py_DECREF(iterator);
      Py_DECREF(exported_names);
      Py_DECREF(commands);
      PyErr_Print();
      fprintf(stderr, "Error: invalid Python command name\n");
      exit(1);
    }
    PyObject* value = PyObject_GetAttrString(commands, chars);
    if (value == nullptr) {
      Py_DECREF(name);
      Py_DECREF(iterator);
      Py_DECREF(exported_names);
      Py_DECREF(commands);
      PyErr_Print();
      fprintf(stderr, "Error: missing openroad.commands.%s\n", chars);
      exit(1);
    }
    if (PyObject_SetAttrString(openroad_module, chars, value) != 0) {
      Py_DECREF(value);
      Py_DECREF(name);
      Py_DECREF(iterator);
      Py_DECREF(exported_names);
      Py_DECREF(commands);
      PyErr_Print();
      fprintf(stderr, "Error: could not export openroad.%s\n", chars);
      exit(1);
    }
    Py_DECREF(value);
    Py_DECREF(name);
  }
  if (PyErr_Occurred()) {
    Py_DECREF(iterator);
    Py_DECREF(exported_names);
    Py_DECREF(commands);
    PyErr_Print();
    fprintf(stderr, "Error: failed while exporting openroad commands\n");
    exit(1);
  }
  Py_DECREF(iterator);
  Py_DECREF(exported_names);
  Py_DECREF(commands);
}

#if PY_VERSION_HEX >= 0x03080000
static void initPython(int argc, char* argv[], const bool exit_after_cmd_file)
#else
static void initPython()
#endif
{
#define X(name)                                                             \
  if (PyImport_AppendInittab("_" #name "_py", PyInit__##name##_py) == -1) { \
    fprintf(stderr, "Error: could not add module _" #name "_py\n");         \
    exit(1);                                                                \
  }
  FOREACH_TOOL(X)
#undef X
#if PY_VERSION_HEX >= 0x03080000
  PyConfig config;
  PyConfig_InitPythonConfig(&config);
  PyConfig_SetBytesArgv(&config, argc, argv);
  config.inspect = !exit_after_cmd_file;
  Py_InitializeFromConfig(&config);
  PyConfig_Clear(&config);
#else
  Py_Initialize();
#endif
#define X(name)                                                               \
  {                                                                           \
    std::string unencoded = utl::base64_decode(name::name##_py_python_inits); \
    PyObject* code                                                            \
        = Py_CompileString(unencoded.c_str(), #name "_py.py", Py_file_input); \
    if (code == nullptr) {                                                    \
      PyErr_Print();                                                          \
      fprintf(stderr, "Error: could not compile " #name "_py\n");             \
      exit(1);                                                                \
    }                                                                         \
    if (PyImport_ExecCodeModule(#name, code) == nullptr) {                    \
      PyErr_Print();                                                          \
      fprintf(stderr, "Error: could not add module " #name "\n");             \
      exit(1);                                                                \
    }                                                                         \
  }
  FOREACH_TOOL_WITHOUT_OPENROAD(X)
#undef X
#undef FOREACH_TOOL
#undef FOREACH_TOOL_WITHOUT_OPENROAD

  // Need to separately handle openroad here because we need both
  // the names "openroad_swig" and "openroad".
  {
    std::string unencoded = utl::base64_decode(ord::ord_py_python_inits);
    PyObject* code
        = Py_CompileString(unencoded.c_str(), "openroad.py", Py_file_input);
    if (code == nullptr) {
      PyErr_Print();
      fprintf(stderr, "Error: could not compile openroad.py\n");
      exit(1);
    }

    PyObject* openroad_module = PyImport_ExecCodeModule("openroad", code);
    if (openroad_module == nullptr) {
      PyErr_Print();
      fprintf(stderr, "Error: could not add module openroad\n");
      exit(1);
    }
    loadOpenRoadPythonFacade(openroad_module);
    Py_DECREF(openroad_module);
  }
}
#endif

static volatile sig_atomic_t fatal_error_in_progress = 0;

// When we enter through main() we have a single tech and design.
// Custom applications using OR as a library might define multiple.
// Such applications won't allocate or use these objects.
//
// Use a wrapper struct to ensure destruction ordering - design
// then tech (members are destroyed in reverse order).
struct TechAndDesign
{
  std::unique_ptr<ord::Tech> tech;
  std::unique_ptr<ord::Design> design;
};

static TechAndDesign the_tech_and_design;

static void handler(int sig)
{
  if (fatal_error_in_progress) {
    raise(sig);
  }
  fatal_error_in_progress = 1;

  std::cerr << "Signal " << sig << " received\n";

  std::cerr << "Stack trace:\n";
  std::cerr << boost::stacktrace::stacktrace();

  signal(sig, SIG_DFL);
  raise(sig);
}

int main(int argc, char* argv[])
{
  // This avoids problems with locale setting dependent
  // C functions like strtod (e.g. 0.5 vs 0,5).
  std::array locales = {"en_US.UTF-8", "C.UTF-8", "C"};
  for (auto locale : locales) {
    if (std::setlocale(LC_ALL, locale) != nullptr) {
      setenv("LC_ALL", locale, /* override */ 1);
      break;
    }
  }

  // Generate a stacktrace on crash
  signal(SIGABRT, handler);
  signal(SIGBUS, handler);
  signal(SIGFPE, handler);
  signal(SIGILL, handler);
  signal(SIGSEGV, handler);

  if (argc == 2 && stringEq(argv[1], "-help")) {
    showUsage(argv[0], init_filename);
    return 0;
  }
  if (argc == 2 && stringEq(argv[1], "-version")) {
    printf("%s %s\n",
           ord::OpenRoad::getVersion(),
           ord::OpenRoad::getGitDescribe());
    return 0;
  }

  log_filename = findCmdLineKey(argc, argv, "-log");
  if (log_filename) {
    std::error_code err_ignore;
    std::filesystem::remove(log_filename, err_ignore);
  }

  metrics_filename = findCmdLineKey(argc, argv, "-metrics");
  if (metrics_filename) {
    std::error_code err_ignored;
    std::filesystem::remove(metrics_filename, err_ignored);
  }

  read_odb_filename = findCmdLineKey(argc, argv, "-db");
  no_settings = findCmdLineFlag(argc, argv, "-no_settings");
  minimize = findCmdLineFlag(argc, argv, "-minimize");
  web_enabled = findCmdLineFlag(argc, argv, "-web");
  web_port_arg = findCmdLineKey(argc, argv, "-web_port");

  cmd_argc = argc;
  cmd_argv = argv;

#ifdef ENABLE_PYTHON3
  if (findCmdLineFlag(cmd_argc, cmd_argv, "-python")) {
    // Setup the app with tcl
    auto* interp = Tcl_CreateInterp();
    Tcl_Init(interp);
    the_tech_and_design.tech = std::make_unique<ord::Tech>(interp);
    the_tech_and_design.design
        = std::make_unique<ord::Design>(the_tech_and_design.tech.get());
    ord::OpenRoad::setOpenRoad(the_tech_and_design.design->getOpenRoad());
    const bool exit = findCmdLineFlag(cmd_argc, cmd_argv, "-exit");
    ord::initOpenRoad(interp, log_filename, metrics_filename, exit);
    if (!findCmdLineFlag(cmd_argc, cmd_argv, "-no_splash")) {
      showSplash();
    }

    utl::Logger* logger = ord::OpenRoad::openRoad()->getLogger();
    if (findCmdLineFlag(cmd_argc, cmd_argv, "-gui")) {
      logger->warn(utl::ORD, 38, "-gui is not yet supported with -python");
    }

    if (!findCmdLineFlag(cmd_argc, cmd_argv, "-no_init")) {
      logger->warn(utl::ORD, 39, ".openroad ignored with -python");
    }

    const char* threads = findCmdLineKey(cmd_argc, cmd_argv, "-threads");
    if (threads) {
      ord::OpenRoad::openRoad()->setThreadCount(threads);
    } else {
      // set to default number of threads
      ord::OpenRoad::openRoad()->setThreadCount(
          ord::OpenRoad::openRoad()->getThreadCount(), false);
    }

#if PY_VERSION_HEX >= 0x03080000
    initPython(cmd_argc, cmd_argv, exit);
    return Py_RunMain();
#else
    initPython();
    std::vector<wchar_t*> args;
    args.push_back(Py_DecodeLocale(cmd_argv[0], nullptr));
    if (!exit) {
      args.push_back(Py_DecodeLocale("-i", nullptr));
    }
    for (int i = 1; i < cmd_argc; i++) {
      args.push_back(Py_DecodeLocale(cmd_argv[i], nullptr));
    }
    return Py_Main(args.size(), args.data());
#endif  // PY_VERSION_HEX >= 0x03080000
  }
#endif  // ENABLE_PYTHON3

  // Set argc to 1 so Tcl_Main doesn't source any files.
  // Tcl_Main never returns.
  Tcl_Main(1, argv, ord::tclAppInit);

  cut::abcStop();

  return 0;
}

#ifdef ENABLE_READLINE
static int tclOrdReadlineInit(Tcl_Interp* interp)
{
  std::array<const char*, 2> readline_cmds
      = {"ord::setup_tclreadline", "::tclreadline::Loop"};

  for (auto cmd : readline_cmds) {
    if (TCL_ERROR == Tcl_Eval(interp, cmd)) {
      return TCL_ERROR;
    }
  }
  return TCL_OK;
}
#endif

// Tcl init executed inside Tcl_Main.
static int tclAppInit(int& argc,
                      char* argv[],
                      const char* init_filename,
                      Tcl_Interp* interp)
{
  bool exit_after_cmd_file = false;
  // first check if gui was requested and launch.
  // gui will call this function again as part of setup
  // ensuring the else {} will be utilized to initialize tcl and OR.
  if (findCmdLineFlag(argc, argv, "-gui")) {
    // gobble up remaining -gui flags if present, since this could result in
    // second invocation of the GUI
    while (findCmdLineFlag(argc, argv, "-gui")) {
      ;
    }

    gui::startGui(argc, argv, interp, "", true, !no_settings, minimize);
  } else {
    // Initialize tcl interpreter and readline.
    exit_after_cmd_file = findCmdLineFlag(argc, argv, "-exit");

#ifdef BAZEL_CURRENT_REPOSITORY
    if (in_bazel::SetupTclEnvironment(interp) == TCL_ERROR) {
      return TCL_ERROR;
    }
#endif

    if (Tcl_Init(interp) == TCL_ERROR) {
      return TCL_ERROR;
    }

#ifdef ENABLE_TCLX
    if (Tclx_Init(interp) == TCL_ERROR) {
      return TCL_ERROR;
    }
#endif

    if (!exit_after_cmd_file) {
      if (ord::SetupTclReadlineLibrary(interp) == TCL_ERROR) {
        printf("Failed to load tclreadline\n");
      }
    }

    ord::initOpenRoad(
        interp, log_filename, metrics_filename, exit_after_cmd_file);

    // Start the web server before splash/thread output so the
    // WebLogSink captures all startup messages for the browser console.
    if (web_enabled) {
      int port = 0;
      if (web_port_arg) {
        const char* end = web_port_arg + std::strlen(web_port_arg);
        auto [ptr, ec] = std::from_chars(web_port_arg, end, port);
        if (ec != std::errc{} || ptr != end || port < 0 || port > 65535) {
          fprintf(
              stderr, "Error: invalid -web_port value '%s'\n", web_port_arg);
          exit(EXIT_FAILURE);
        }
      }
      ord::OpenRoad::openRoad()->getWebServer()->serve(port);
    }

    bool no_splash = findCmdLineFlag(argc, argv, "-no_splash");
    if (!no_splash) {
      showSplash();
    }

    const char* threads = findCmdLineKey(argc, argv, "-threads");
    if (threads) {
      ord::OpenRoad::openRoad()->setThreadCount(threads, !no_splash);
    } else {
      // set to default number of threads
      ord::OpenRoad::openRoad()->setThreadCount(
          ord::OpenRoad::openRoad()->getThreadCount(), false);
    }

    // gui::Gui::enabled() is true when a HeadlessViewer is installed
    // (which the web server does).  But addRestoreStateCommand() only
    // works with the Qt event loop — the web server executes scripts
    // directly on the main thread, like the non-GUI path.
    const bool gui_enabled = gui::Gui::enabled() && !web_enabled;

    if (read_odb_filename) {
      std::string cmd = fmt::format("read_db {{{}}}", read_odb_filename);
      if (!gui_enabled) {
        if (Tcl_Eval(interp, cmd.c_str()) != TCL_OK) {
          fprintf(stderr,
                  "Error: failed to read_db %s: %s\n",
                  read_odb_filename,
                  Tcl_GetStringResult(interp));
          exit(1);
        }
      } else {
        gui::Gui::get()->addRestoreStateCommand(cmd);
      }
    }

    const char* home = getenv("HOME");
    if (!findCmdLineFlag(argc, argv, "-no_init") && home) {
      const char* restore_state_cmd = "include -echo -verbose {{{}}}";
      std::filesystem::path init(home);
      init /= init_filename;
      if (std::filesystem::is_regular_file(init)) {
        if (!gui_enabled) {
          sourceTclFile(init.c_str(), true, true, interp);
        } else {
          // need to delay loading of file until after GUI is completed
          // initialized
          gui::Gui::get()->addRestoreStateCommand(
              fmt::format(FMT_RUNTIME(restore_state_cmd), init.string()));
        }
      }
    }

    if (argc > 2 || (argc > 1 && argv[1][0] == '-')) {
      showUsage(argv[0], init_filename);
      exit(1);
    } else {
      if (argc == 2) {
        char* cmd_file = argv[1];
        if (cmd_file) {
          if (!gui_enabled) {
            int result = sourceTclFile(cmd_file, false, false, interp);
            if (exit_after_cmd_file) {
              int exit_code = (result == TCL_OK) ? EXIT_SUCCESS : EXIT_FAILURE;
              exit(exit_code);
            }
          } else {
            // need to delay loading of file until after GUI is completed
            // initialized
            gui::Gui::get()->addRestoreStateCommand(
                fmt::format("source {{{}}}", cmd_file));
            if (exit_after_cmd_file) {
              gui::Gui::get()->addRestoreStateCommand("exit");
            }
          }
        }
      }
    }

    // Block until the web server is stopped (like QApplication::exec()
    // for the GUI).  After this returns, fall through to readline.
    if (web_enabled) {
      auto* server = ord::OpenRoad::openRoad()->getWebServer();
      server->waitForStop();
      // `exit` typed in the browser Tcl widget signalled stop; do the
      // real process exit now from the main thread (worker threads are
      // already joined by stop()).
      if (server->exitRequested()) {
        exit(EXIT_SUCCESS);
      }
    }
  }
#ifdef ENABLE_READLINE
  // Initialize readline unless the Qt GUI is active (it has its own
  // script widget).  The web viewer's headless mode still needs the
  // terminal prompt.
  if (!gui::Gui::hasUI() && !exit_after_cmd_file) {
    return tclOrdReadlineInit(interp);
  }
#endif
  return TCL_OK;
}

int ord::tclAppInit(Tcl_Interp* interp)
{
  the_tech_and_design.tech = std::make_unique<ord::Tech>(interp);
  the_tech_and_design.design
      = std::make_unique<ord::Design>(the_tech_and_design.tech.get());
  ord::OpenRoad::setOpenRoad(the_tech_and_design.design->getOpenRoad());

  // This is to enable Design.i where a design arg can be
  // retrieved from the interpreter.  This is necessary for
  // cases with more than one interpreter (ie more than one Design).
  // This should replace the use of the singleton OpenRoad::openRoad().
  Tcl_SetAssocData(interp, "design", nullptr, the_tech_and_design.design.get());

#ifdef ENABLE_PYTHON3
  Tcl_CreateCommand(interp, "python", pythonTclCmd, nullptr, nullptr);
  Tcl_CreateCommand(interp, "py", pythonTclCmd, nullptr, nullptr);
#endif

  return ord::tclInit(interp);
}

int ord::tclInit(Tcl_Interp* interp)
{
  return tclAppInit(cmd_argc, cmd_argv, init_filename, interp);
}

static void showUsage(const char* prog, const char* init_filename)
{
  printf("Usage: %s [-help] [-version] [-no_init] [-no_splash] [-exit] ", prog);
  printf("[-gui] [-web] [-threads count|max] [-log file_name] ");
  printf("[-metrics file_name] [-db file_name] [-no_settings] [-minimize] ");
  printf("cmd_file\n");
  printf("  -help                 show help and exit\n");
  printf("  -version              show version and exit\n");
  printf("  -no_init              do not read %s init file\n", init_filename);
  printf("  -threads count|max    use count threads\n");
  printf("  -no_splash            do not show the license splash at startup\n");
  printf("  -exit                 exit after reading cmd_file\n");
  printf("  -gui                  start in gui mode\n");
  printf("  -web                  start in web viewer mode\n");
  printf("  -web_port port        web server port (default auto-assigned)\n");
  printf("  -minimize             start the gui minimized\n");
  printf("  -no_settings          do not load the previous gui settings\n");
#ifdef ENABLE_PYTHON3
  printf(
      "  -python               start with python interpreter [limited to db "
      "operations]\n");
#endif
  printf("  -log <file_name>      write a log in <file_name>\n");
  printf(
      "  -metrics <file_name>  write metrics in <file_name> in JSON format\n");
  printf("  -db <file_name>      open a .odb database at startup\n");
  printf("  cmd_file              source cmd_file\n");
}

static void showSplash()
{
  utl::Logger* logger = ord::OpenRoad::openRoad()->getLogger();
  logger->report("OpenROAD {} {}",
                 ord::OpenRoad::getVersion(),
                 ord::OpenRoad::getGitDescribe());
  logger->report(
      "Features included (+) or not (-): "
      "{}GPU {}GUI {}Python{}",
      ord::OpenRoad::getGPUCompileOption() ? "+" : "-",
      ord::OpenRoad::getGUICompileOption() ? "+" : "-",
      ord::OpenRoad::getPythonCompileOption() ? "+" : "-",
#ifdef BAZEL_CURRENT_REPOSITORY
      strcasecmp(BUILD_TYPE, "opt") == 0
#else
      strcasecmp(BUILD_TYPE, "release") == 0
#endif
          ? ""
          : fmt::format(" : {}", BUILD_TYPE));
  logger->report(
      "This program is licensed under the BSD-3 license. See the LICENSE file "
      "for details.");
  logger->report(
      "Components of this program may be licensed under more restrictive "
      "licenses which must be honored.");
}
