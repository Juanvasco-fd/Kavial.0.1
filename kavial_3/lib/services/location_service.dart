import 'dart:async';
import 'package:geolocator/geolocator.dart';

//Usa geolocator para ser mas robusto e inteligente
class LocationService {

  // 💡 MÉTODO COMBINADO: Verifica permisos y si el servicio GPS está activo.
  //    Devuelve 'true' solo si todo está listo para empezar.
  Future<bool> initialize() async {
    // 1. Verificar si el servicio de ubicación del dispositivo está activado.
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // El servicio de ubicación está desactivado. No podemos continuar.
      // Opcionalmente, podrías guiar al usuario a la configuración.
      // await Geolocator.openLocationSettings();
      return false;
    }

    // 2. Verificar los permisos de la aplicación.
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // El usuario rechazó la solicitud de permisos.
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Los permisos están denegados permanentemente. La única forma de arreglarlo
      // es que el usuario vaya manualmente a la configuración de la app.
      // Opcionalmente, podrías guiarlo.
      // await Geolocator.openAppSettings();
      return false;
    }

    // Si llegamos aquí, los servicios y los permisos están activos.
    return true;
  }

  // 💡 DEVUELVE DIRECTAMENTE EL STREAM: La UI se encargará de escucharlo.
  //    No necesitamos gestionar la suscripción (_sub) dentro de esta clase.
  Stream<Position> onLocationChanged() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Notificar cuando el dispositivo se mueva 10 metros.
    );
    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

// El método dispose() ya no es necesario aquí, ya que el StreamBuilder
// o el widget que consuma el stream se encargará de cancelar la suscripción.
}
