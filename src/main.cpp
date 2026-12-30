// La entrada de Mario Party 2 en la Xbox (UWP). El juego se compila como bibliotecas (-DUWP_BUILD=ON), su main() pasa a llamarse
// marioparty2_uwp_main() y se llama desde aquí, con todo lo que en el PC da por hecho ya preparado.
//
// 1. La carpeta del paquete es de solo lectura: la ROM, los ajustes y las partidas van en LocalState, que es la que enseña el
//    Device Portal. recompui_uwp_data_path se lo dice al juego.
// 2. En una consola no se ve lo que escribe el programa: va a salida.txt y errores.txt. arranque.txt cuenta el arranque y las
//    caídas, y ritmo.txt, cada 10 s, a cuántas imágenes va: así se mide sin capturas, que lo frenan.
// 3. El SDL2 de la consola no sabe encender todo de una vez: sus partes se encienden una a una, y los mandos, por WGI.
// 4. argumentos.txt, si existe en LocalState, le pasa opciones al juego (una por línea; con --boot entra en la ROM sin esperar a
//    que nadie pulse «Start Game»), y entorno.txt, variables de entorno (CLAVE=valor). Sirven para probar desde el PC sin volver a
//    instalar.
#include <windows.h>
#include <delayimp.h>

#include <atomic>
#include <csignal>
#include <cstdarg>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <exception>
#include <string>
#include <thread>
#include <vector>

#include <winrt/Windows.ApplicationModel.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Security.ExchangeActiveSyncProvisioning.h>
#include <winrt/Windows.Storage.h>
#include <winrt/Windows.System.h>
#include <winrt/Windows.UI.Core.h>
#include <winrt/Windows.UI.ViewManagement.h>

#define SDL_MAIN_HANDLED
#include <SDL.h>

int marioparty2_uwp_main(int argc, char **argv);  // el main() del juego (src/main/main.cpp)
extern "C" {
extern char recompui_uwp_data_path[512];               // la carpeta de datos (RecompFrontend, util/file.cpp)
__declspec(dllimport) void *uwp_GetWindowReference();  // libuwp: la ventana, para los hilos que no son el suyo
// Las cabeceras las esconden a las aplicaciones de la Store, pero el sistema las tiene
__declspec(dllimport) PVOID WINAPI AddVectoredExceptionHandler(ULONG, PVECTORED_EXCEPTION_HANDLER);
__declspec(dllimport) USHORT WINAPI RtlCaptureStackBackTrace(ULONG, ULONG, PVOID *, PULONG);
}
// RecompFrontend, ui_state.cpp: las imágenes enseñadas, y lo que duró la más larga, en µs
extern std::atomic<uint32_t> recompui_frames_shown, recompui_frame_gap;

static const ULONGLONG g_abierto = GetTickCount64();
static std::wstring g_datos;  // LocalState, con la barra al final

static std::string Utf8(const std::wstring &t) {
  std::string s(WideCharToMultiByte(CP_UTF8, 0, t.data(), (int)t.size(), nullptr, 0, nullptr, nullptr), 0);
  WideCharToMultiByte(CP_UTF8, 0, t.data(), (int)t.size(), s.data(), (int)s.size(), nullptr, nullptr);
  return s;
}

static void Escribe(const wchar_t *archivo, const char *formato, va_list lista) {
  if (g_datos.empty()) return;
  FILE *f = _wfsopen((g_datos + archivo).c_str(), L"a", _SH_DENYNO);
  if (!f) return;
  fprintf(f, "%7.1f s  ", (GetTickCount64() - g_abierto) / 1000.0);
  vfprintf(f, formato, lista);
  fputc('\n', f);
  fclose(f);
}
static void Apunta(const char *formato, ...) {
  va_list lista;
  va_start(lista, formato);
  Escribe(L"arranque.txt", formato, lista);
  va_end(lista);
}
static void Ritmo(const char *formato, ...) {
  va_list lista;
  va_start(lista, formato);
  Escribe(L"ritmo.txt", formato, lista);
  va_end(lista);
}

static std::vector<std::string> Lineas(const wchar_t *archivo) {
  std::vector<std::string> lineas;
  FILE *f = _wfsopen((g_datos + archivo).c_str(), L"rb", _SH_DENYNO);
  if (!f) return lineas;
  for (char l[2048]; fgets(l, sizeof(l), f);) {
    l[strcspn(l, "\r\n")] = 0;
    if (*l && *l != '#') lineas.push_back(l);
  }
  fclose(f);
  return lineas;
}

// ---- Las caídas

static std::string Donde(const void *direccion) {
  HMODULE m = nullptr;
  wchar_t ruta[512] = L"(sin módulo)";
  if (GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, (LPCWSTR)direccion, &m) && m)
    GetModuleFileNameW(m, ruta, 512);
  const wchar_t *nombre = wcsrchr(ruta, L'\\');
  char texto[600];
  snprintf(texto, sizeof(texto), "%s+0x%llX", Utf8(nombre ? nombre + 1 : ruta).c_str(), (unsigned long long)((const char *)direccion - (const char *)m));
  return texto;
}
static void Pila() {
  void *pila[32];
  const USHORT n = RtlCaptureStackBackTrace(2, 32, pila, nullptr);
  for (USHORT i = 0; i < n; i++) Apunta("    %s", Donde(pila[i]).c_str());
}
// Solo mira: lo que el juego sepa recoger, lo sigue recogiendo él
static LONG CALLBACK Caida(EXCEPTION_POINTERS *e) {
  static long cuantas;
  const EXCEPTION_RECORD *r = e->ExceptionRecord;
  if (r->ExceptionCode < 0xC0000000 || r->ExceptionCode == 0xE06D7363 || InterlockedIncrement(&cuantas) > 12) return EXCEPTION_CONTINUE_SEARCH;
  Apunta("EXCEPCIÓN 0x%08lX en %s", r->ExceptionCode, Donde(r->ExceptionAddress).c_str());
  if (r->ExceptionCode == EXCEPTION_ACCESS_VIOLATION && r->NumberParameters >= 2)
    Apunta("    %s 0x%llX", r->ExceptionInformation[0] ? "escribiendo en" : "leyendo de", (unsigned long long)r->ExceptionInformation[1]);
  Pila();
  return EXCEPTION_CONTINUE_SEARCH;
}
// Sin esto, cualquier llamada del CRT con un argumento malo cierra el programa sin dejar rastro
static void Invalido(const wchar_t *, const wchar_t *, const wchar_t *, unsigned, uintptr_t) {
  static long cuantas;
  if (InterlockedIncrement(&cuantas) > 12) return;
  Apunta("argumento inválido en el CRT");
  Pila();
}
static void AlTerminar() {
  Apunta("std::terminate");
  Pila();
  TerminateProcess(GetCurrentProcess(), 3);
}
// abort() no pasa por ninguno de los de arriba
static void AlAbortar(int) {
  Apunta("abort()");
  Pila();
  TerminateProcess(GetCurrentProcess(), 3);
}

// Las bibliotecas que la consola puede no tener se enlazan con /delayload: si falta una, o una función suya, la llamada devuelve 0,
// que es como fallan todas ellas, y no se cae el juego.
static INT_PTR WINAPI Nada() { return 0; }
static FARPROC WINAPI SinBiblioteca(unsigned que, PDelayLoadInfo d) {
  if (que != dliFailLoadLib && que != dliFailGetProc) return nullptr;
  static std::string dichas;
  if (dichas.find(d->szDll) == std::string::npos) {
    dichas += d->szDll;
    Apunta("la consola no tiene %s (error %lu)", d->szDll, d->dwLastError);
  }
  return que == dliFailLoadLib ? (FARPROC)GetModuleHandleW(nullptr) : (FARPROC)Nada;
}
extern "C" const PfnDliHook __pfnDliFailureHook2 = SinBiblioteca;

// ---- El ritmo, cada 10 s

static void MideRitmo() {
  auto antes = GetTickCount64();
  uint32_t habia = recompui_frames_shown.load();
  for (unsigned renglones = 0; renglones < 6000;) {
    Sleep(10000);
    const auto ahora = GetTickCount64();
    const uint32_t hay = recompui_frames_shown.load(), larga = recompui_frame_gap.exchange(0);
    if (hay != habia) {
      Ritmo("%5.1f imágenes por segundo, la más larga %.0f ms · %.0f MB", (hay - habia) * 1000.0 / (ahora - antes), larga / 1000.0,
            winrt::Windows::System::MemoryManager::AppMemoryUsage() / 1048576.0);
      renglones++;
    }
    antes = ahora, habia = hay;
  }
}

// ---- El arranque

static void Guarda(const wchar_t *archivo, const wchar_t *anterior) {
  MoveFileExW((g_datos + archivo).c_str(), (g_datos + anterior).c_str(), MOVEFILE_REPLACE_EXISTING);
}

static void Prepara() {
  const std::wstring carpeta{winrt::Windows::Storage::ApplicationData::Current().LocalFolder().Path()};
  g_datos = carpeta + L"\\";
  strncpy_s(recompui_uwp_data_path, Utf8(carpeta).c_str(), _TRUNCATE);
  SetCurrentDirectoryW(carpeta.c_str());
  Guarda(L"arranque.txt", L"arranque-anterior.txt");
  Guarda(L"ritmo.txt", L"ritmo-anterior.txt");
  Guarda(L"salida.txt", L"salida-anterior.txt");
  Guarda(L"errores.txt", L"errores-anterior.txt");
  const auto v = winrt::Windows::ApplicationModel::Package::Current().Id().Version();
  const winrt::Windows::Security::ExchangeActiveSyncProvisioning::EasClientDeviceInformation consola;
  using winrt::Windows::System::MemoryManager;
  Apunta("versión %u.%u.%u.%u en %s · %s · %.0f MB", v.Major, v.Minor, v.Build, v.Revision, winrt::to_string(consola.SystemProductName()).c_str(),
         winrt::to_string(consola.SystemSku()).c_str(), MemoryManager::AppMemoryUsageLimit() / 1048576.0);
  AddVectoredExceptionHandler(1, Caida);
  std::set_terminate(AlTerminar);
  signal(SIGABRT, AlAbortar);
  // Antes de tocar stderr: aquí no hay ninguno, y reabrirlo es ya un argumento inválido
  _set_invalid_parameter_handler(Invalido);
  // Con _wfreopen y no freopen_s, que no deja a nadie más leer el archivo mientras el juego está abierto
  if (_wfreopen((g_datos + L"salida.txt").c_str(), L"w", stdout)) setvbuf(stdout, nullptr, _IONBF, 0);
  if (_wfreopen((g_datos + L"errores.txt").c_str(), L"w", stderr)) setvbuf(stderr, nullptr, _IONBF, 0);
  for (const std::string &l : Lineas(L"entorno.txt")) {
    const size_t igual = l.find('=');
    if (igual == std::string::npos) continue;
    const std::string clave = l.substr(0, igual);
    _putenv_s(clave.c_str(), l.c_str() + igual + 1);
    SDL_setenv(clave.c_str(), l.c_str() + igual + 1, 1);  // el SDL2 de la consola lleva las suyas aparte
    Apunta("entorno: %s", l.c_str());
  }
}

static void EnciendeSDL() {
  SDL_SetHint(SDL_HINT_JOYSTICK_WGI, "1");
  SDL_SetHint(SDL_HINT_JOYSTICK_RAWINPUT, "0");
  SDL_SetHint(SDL_HINT_WINRT_HANDLE_BACK_BUTTON, "1");  // si no, el botón B puede sacar del juego
  static const struct { const char *nombre; Uint32 cual; } partes[] = {
    {"la imagen", SDL_INIT_VIDEO}, {"los mandos", SDL_INIT_GAMECONTROLLER | SDL_INIT_JOYSTICK}, {"el sonido", SDL_INIT_AUDIO}};
  for (const auto &p : partes)
    if (SDL_InitSubSystem(p.cual)) Apunta("SDL no enciende %s: %s", p.nombre, SDL_GetError());
}

static int Arranca(int, char **) {
  Prepara();
  try {
    auto ventana = winrt::Windows::UI::Core::CoreWindow::GetForCurrentThread();
    ventana.Activate();  // sin esto la consola lo da por colgado
    using namespace winrt::Windows::UI::ViewManagement;
    ApplicationView::GetForCurrentView().SetDesiredBoundsMode(ApplicationViewBoundsMode::UseCoreWindow);
  } catch (const winrt::hresult_error &e) {
    Apunta("la ventana: 0x%08X", (unsigned)e.code());
  }
  EnciendeSDL();
  uwp_GetWindowReference();  // una vez desde aquí: los demás hilos ya la encuentran
  std::thread(MideRitmo).detach();

  std::vector<std::string> opciones = Lineas(L"argumentos.txt");
  opciones.insert(opciones.begin(), "MarioParty2");
  std::vector<char *> argv;
  for (std::string &o : opciones) argv.push_back(o.data());
  argv.push_back(nullptr);
  for (size_t i = 1; i < opciones.size(); i++) Apunta("opción: %s", opciones[i].c_str());
  Apunta("empieza el juego");
  int r = 1;
  try {
    r = marioparty2_uwp_main((int)opciones.size(), argv.data());
    Apunta("el juego terminó con %d", r);
  } catch (const std::exception &e) {
    Apunta("excepción sin recoger: %s", e.what());
  } catch (const winrt::hresult_error &e) {
    Apunta("excepción sin recoger: 0x%08X", (unsigned)e.code());
  }
  return r;
}

int CALLBACK WinMain(HINSTANCE, HINSTANCE, LPSTR, int) {
  winrt::init_apartment();
  return SDL_WinRTRunApp(Arranca, nullptr);
}
