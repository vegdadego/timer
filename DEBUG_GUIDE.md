# 🐛 Guía de Debug - Timer App

## 🔍 Problema Actual
El botón OK del diálogo no está funcionando. Hemos agregado logs de debug para identificar el problema.

---

## 🚀 Cómo Probar y Ver Logs

### 1. Ejecutar la Aplicación
```bash
cd timer
flutter run --debug
```

### 2. Probar el Cambio de Duración
1. **Toca el timer** (ej: `01:00`)
2. **Aparece el diálogo** con el campo de texto
3. **Ingresa un número** (ej: `120`)
4. **Presiona OK**

### 3. Ver los Logs de Debug
En la consola deberías ver algo como:
```
DurationDialog: OK pressed
DurationDialog: Parsed duration: 120
DurationDialog: Valid duration, adding event
DurationDialog: Got bloc, adding event with duration: 120
DurationDialog: Event added successfully
TimerBloc: _onDurationChanged called with duration: 120
TimerBloc: New state emitted with duration: 120
```

---

## 🔍 Posibles Problemas

### Si NO ves los logs:
- El diálogo no se está mostrando
- El botón OK no está funcionando

### Si ves "DurationDialog: OK pressed" pero no más logs:
- Problema con `int.tryParse()`
- El valor ingresado no es válido

### Si ves "Valid duration, adding event" pero no más logs:
- Problema con `context.read<TimerBloc>()`
- El BLoC no está disponible en el contexto

### Si ves "Event added successfully" pero no más logs:
- El evento se está enviando pero el BLoC no lo está recibiendo
- Problema con el handler del BLoC

---

## 🛠️ Soluciones Rápidas

### Si el diálogo no aparece:
```dart
// En timer_text.dart, verificar que el GestureDetector esté funcionando
onTap: state is TimerInitial
    ? () {
        print('TimerText: Tapped!'); // Agregar este print
        _showDurationDialog(context, duration);
      }
    : null,
```

### Si el botón OK no responde:
```dart
// En duration_dialog.dart, verificar que el botón esté conectado
ElevatedButton(
  onPressed: () {
    print('DurationDialog: OK button pressed!'); // Agregar este print
    _submitDuration();
  },
  child: const Text('OK'),
),
```

---

## 📱 Prueba Paso a Paso

1. **Ejecuta la app:**
   ```bash
   flutter run --debug
   ```

2. **Toca el timer** - Deberías ver:
   ```
   TimerText: Tapped!
   ```

3. **Aparece el diálogo** - Deberías ver el campo de texto

4. **Ingresa 120** en el campo

5. **Presiona OK** - Deberías ver:
   ```
   DurationDialog: OK pressed
   DurationDialog: Parsed duration: 120
   DurationDialog: Valid duration, adding event
   DurationDialog: Got bloc, adding event with duration: 120
   DurationDialog: Event added successfully
   TimerBloc: _onDurationChanged called with duration: 120
   TimerBloc: New state emitted with duration: 120
   ```

6. **El diálogo se cierra** y el timer debería mostrar `02:00`

---

## 🎯 Qué Buscar

- **¿Aparece el diálogo?** → Si no, problema con `GestureDetector`
- **¿Funciona el botón OK?** → Si no, problema con el botón
- **¿Se parsea el número?** → Si no, problema con `int.tryParse()`
- **¿Se encuentra el BLoC?** → Si no, problema de contexto
- **¿Se envía el evento?** → Si no, problema con `timerBloc.add()`
- **¿Se recibe el evento?** → Si no, problema con el handler

---

## 🔧 Si Nada Funciona

Si no ves ningún log, el problema podría ser:

1. **Hot reload no funcionó** - Haz `R` para hot restart
2. **La app no se ejecutó** - Verifica que no hay errores de compilación
3. **El dispositivo no está conectado** - Verifica la conexión

---

## 📞 Reportar Resultados

Después de probar, reporta:
1. ¿Qué logs ves en la consola?
2. ¿En qué paso se detiene?
3. ¿El diálogo aparece?
4. ¿El botón OK responde?

Con esta información podremos identificar exactamente dónde está el problema.

---

**¡Prueba ahora y reporta los resultados!** 🚀
