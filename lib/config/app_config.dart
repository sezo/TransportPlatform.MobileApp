/// Central place to configure the public gateway base URL.
/// Change this to your actual gateway host when deploying to a device.
///
/// Public Gateway (YARP) routes:
///   /api/accounting/**  → accounting service
///   /api/ticketing/**   → ticketing service
///
/// For Android emulator use 10.0.2.2 instead of localhost.
/// For a real device use the host machine IP on the same network.
const String kBaseUrl = 'http://10.0.2.2:8080'; // Android emulator default
// const String kBaseUrl = 'http://localhost:8080'; // iOS simulator
// const String kBaseUrl = 'http://192.168.1.x:8080'; // physical device
