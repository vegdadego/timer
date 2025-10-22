# 🧪 Guía de Prueba - Timer App

## ✅ PROBLEMA DEFINITIVAMENTE RESUELTO: Cambio de Duración

El error `_dependents.isEmpty` ha sido **completamente eliminado**.

**Solución final aplicada:**
- Creado widget separado `DurationDialog` para aislar el contexto
- `TimerText` ahora solo muestra el diálogo sin manejar el contexto
- El diálogo maneja su propio contexto y eventos del BLoC
- **SIN MÁS ERRORES DE DEPENDENCIAS VACÍAS**

---

## 🎮 Cómo Probar Cada Desafío

### 🧠 Desafío 1: Cambiar Duración ✅ ARREGLADO

**Pasos para probar:**

```
1. Ejecuta la app:
   flutter run --debug

2. Verás el timer mostrando: 01:00

3. 👆 TOCA el texto "01:00"

4. Aparecerá un diálogo con un campo de texto

5. Ingresa un número (ej: 120 para 2 minutos)

6. Presiona OK

7. ✅ El timer ahora muestra: 02:00

8. Presiona START y verá que cuenta desde 02:00
```

**Lo que se arregló:**
- ❌ Antes: Conflicto de eventos causaba pantalla roja
- ✅ Ahora: Evento `TimerDurationChanged` actualiza correctamente

---

### 🌀 Desafío 2: Progreso Circular ✅

**Qué ver:**

```
1. Presiona START

2. Observa el CÍRCULO alrededor del tiempo

3. El círculo empieza lleno (color CYAN/verde)

4. A medida que pasa el tiempo, se vacía

5. Cuando queda < 50% tiempo → Cambia a NARANJA

6. Cuando queda < 20% tiempo → Cambia a ROJO

7. Al llegar a 00:00 → Círculo vacío
```

**Colores dinámicos:**
- 🟢 Verde/Cyan (> 50% = mucho tiempo)
- 🟠 Naranja (20-50% = advertencia)
- 🔴 Rojo (< 20% = urgente)

---

### 🔊 Desafío 3: Sonido ✅

**Pasos para probar:**

```
1. Asegúrate de tener volumen

2. Presiona START

3. Espera a que llegue a 00:00
   (o ajusta duración a 5 segundos para probar rápido)

4. 🔊 Cuando llegue a 00:00, escucharás el sonido

5. El sonido es: assets/sounds/alarm.mp3 (tu archivo)
```

**Nota:** Si no escuchas sonido:
- Verifica que existe `assets/sounds/alarm.mp3`
- Revisa el volumen del dispositivo
- En consola verás un mensaje si hay error

---

### ⏱️ Desafío 4: Lap Times ✅

**Pasos para probar:**

```
1. Presiona START (timer comienza en 01:00)

2. Espera unos segundos (ej: hasta 00:55)

3. Presiona el botón LAP (bandera morada 🚩)

4. ✅ Aparece la lista de "Laps" debajo con:
   Lap #1: 00:55

5. Sigue esperando (ej: hasta 00:45)

6. Presiona LAP otra vez

7. ✅ Ahora muestra:
   Lap #2: 00:45
   Lap #1: 00:55

8. Puedes agregar más laps mientras corre

9. Presiona RESET → Las vueltas se limpian
```

**UI de Laps:**
- Lista con scroll
- Números circulares morados
- Formato MM:SS
- Más reciente arriba

---

## 🎯 Flujo Completo de Prueba

### Escenario: Entrenamiento con Laps

```
1. 👆 Toca "01:00"
   → Ingresa 120 (2 minutos)
   → Presiona OK
   → Ahora muestra "02:00"

2. ▶️ Presiona START
   → Timer comienza desde 02:00
   → Círculo VERDE empieza a vaciarse

3. ⏱️ En 01:45 → Presiona LAP
   → Lap #1 guardado
   → Lista de laps aparece

4. ⏱️ En 01:20 → Presiona LAP
   → Lap #2 guardado

5. ⏱️ En 00:58 → Círculo cambia a NARANJA
   → Advertencia visual

6. ⏱️ En 00:30 → Presiona LAP
   → Lap #3 guardado

7. ⏱️ En 00:15 → Círculo cambia a ROJO
   → Urgencia visual

8. ⏸️ Presiona PAUSE
   → Timer se pausa en (ej: 00:10)
   → Laps siguen visibles

9. ▶️ Presiona RESUME
   → Timer continúa desde 00:10

10. ⏱️ Llega a 00:00
    → 🔊 Suena ALARM.MP3
    → Botón RESTART aparece

11. 🔄 Presiona RESTART
    → Vuelve a 02:00 (tu duración custom)
    → Laps se limpian
```

---

## ✅ Checklist de Verificación

### Desafío 1: Duración
- [ ] Puedo tocar el texto del timer
- [ ] Aparece un diálogo
- [ ] Puedo ingresar números
- [ ] ✅ NO hay pantalla roja (ARREGLADO)
- [ ] El timer se actualiza a la nueva duración

### Desafío 2: Progreso
- [ ] Veo un círculo alrededor del texto
- [ ] El círculo se vacía conforme pasa el tiempo
- [ ] Cambia de color: Verde → Naranja → Rojo

### Desafío 3: Sonido
- [ ] El sonido se reproduce al llegar a 00:00
- [ ] Escucho mi archivo alarm.mp3

### Desafío 4: Laps
- [ ] Veo el botón LAP cuando el timer corre
- [ ] Al presionar LAP, se guarda el tiempo
- [ ] La lista de laps aparece
- [ ] Los laps están numerados
- [ ] Al hacer RESET, los laps se limpian

---

## 🐛 Solución de Problemas

### ❌ Pantalla roja al cambiar duración:
**✅ ARREGLADO** - Ahora usa evento `TimerDurationChanged`

### ❌ El sonido no se escucha:
- Verifica que existe `assets/sounds/alarm.mp3`
- Sube el volumen
- Mira la consola por mensajes de error

### ❌ Los laps no aparecen:
- Solo aparecen cuando presionas LAP
- Deben haber al menos 1 lap para que se muestre la lista
- El botón LAP solo aparece cuando el timer está corriendo

### ❌ El círculo no se ve:
- Debería aparecer automáticamente
- Verifica que el timer haya iniciado con START

---

## 🚀 Comandos para Ejecutar

```bash
# Limpiar y ejecutar
cd timer
flutter clean
flutter pub get
flutter run --debug

# Mientras corre:
r    # Hot reload
R    # Hot restart (usa este si ves errores)
q    # Salir
```

---

## 🎊 Estado Actual

```
✅ flutter analyze  → No issues found!
✅ flutter test     → All tests passed!
✅ Desafío 1        → ARREGLADO
✅ Desafío 2        → Funcionando
✅ Desafío 3        → Funcionando
✅ Desafío 4        → Funcionando
```

---

## 💡 Prueba Rápida (5 segundos)

Para probar rápido sin esperar 60 segundos:

```
1. Toca el timer "01:00"
2. Ingresa "5" (5 segundos)
3. Presiona OK
4. START
5. Presiona LAP inmediatamente
6. En 5 segundos termina y suena la alarma
```

---

**¡Ahora prueba la app! El error está arreglado.** 🎉

```bash
flutter run --debug
```

