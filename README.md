# ⚡ Modo Supervivencia (Survival App)

**No es otra app de finanzas estática. Es un organismo vivo que te castiga cuando te portas mal.**

Modo Supervivencia es una aplicación hiper-reactiva diseñada para inyectar disciplina drástica en tus finanzas usando **Psicología Visual, Fricción Intencional y Machine Learning Estadístico**. Su diseño está inspirado en sistemas de vida críticos de videojuegos ("Survival Mode"), con una estética *Liquid Glass* fluida que reacciona físicamente a tus irresponsabilidades.

---

## 🧠 Cerebro (Core Engine)
Todo sucede en segundo plano, en memoria, de forma autónoma. No requiere conexiones a APIs ni IAs de servidores externos. Es biológico y se divide en cuatro potentes motores:

### 1. 💵 Money Engine
El sistema circulatorio de la app. 
- **Cálculo de Saldo Real:** No solo suma y resta; entiende la liquidez inmediata.
- **Dinero Comprometido:** Separa automáticamente lo que ya "no es tuyo" (deudas próximas, ahorros intocables, presupuestos de eventos).
- **Actualización en Tiempo Real:** Cada centavo que entra o sale recalibra todo el sistema instantáneamente.

### 2. 🎯 Daily Limit Engine
Tu brújula de supervivencia diaria.
- **Cálculo de Gasto Diario:** Determina cuánto puedes gastar "hoy" para llegar vivo al final del mes.
- **Redistribución Dinámica:** Si gastas de más hoy, el motor recalcula y recorta el presupuesto de los días siguientes automáticamente.
- **Adaptación Geométrica:** Se ajusta a cambios bruscos en tus ingresos o fechas de pago.

### 3. 🚫 Impulse Engine
El detector de vicios y debilidades.
- **Detección de Patrones:** Identifica ráfagas de gastos en categorías no esenciales (Antojos, Entretenimiento).
- **Conteo de Repeticiones:** Rastrea la frecuencia de ataques impulsivos en ventanas de 48 horas.
- **Lanzamiento de Alertas:** Dispara las barreras de fricción y el bloqueo de botones cuando detecta comportamiento tóxico.

### 4. ⚠️ Risk Engine
El oráculo del desastre inminente.
- **Cálculo de Nivel de Riesgo:** Usa Medias Móviles Exponenciales (EMA) para medir la "temperatura" de tu economía.
- **Predicción de Colapso:** Calcula con precisión matemática cuántos días te quedan antes de llegar a cero (Ej: *"En 3 días estás en 0"*).
- **Activación de Modo Crisis:** Si el nivel de riesgo cruza el umbral crítico, el motor toma el control de la UI, activa blurs agresivos y cambia el tono del coach a modo "Sargento".

## 🌊 Inmersión: "Liquid UI" (Capa de Presentación)
La interfaz no te dice que estás pobre. Te hace **sentir** que lo estás.

1. **Pantallas Vivas:** El Dashboard se contorsiona. El blur de las tarjetas (*Glassmorphism*) se opaca y oscurece mientras la variable de estrés `animationTension` sube de 0 a 1.
2. **Gravedad Turbulenta:** Tu saldo principal flota. Si tus finanzas van de maravilla, se mueve como una brisa pacífica. Si estás quebrado, se sacude agónicamente en modo Lissajous.
3. **Bloqueos de Fricción (Penalty Timer):** Si la app detecta que eres compulsivo e intentas registrar un "*Antojo*", te penalizará antes de permitirte pulsar. Vibrará con odio (Haptic Heavy) y paralizará el botón durante 3 segundos exigiéndote un tiempo de *Micro-Reflexión* frente al reloj.

## ⚙️ Capa de Control (State Management)
El puente invisible. Es lo que permite que el Cerebro modifique la Realidad al instante. Arquitetado sobre `Provider` y el patrón **ChangeNotifier**.

- **Reacción Instantánea:** Escucha cada evento nuevo (un dictado por voz, una transacción manual) y actualiza el árbol de widgets sin parpadeos.
- **Control Omnipotente:** Si el motor predictivo deduce que pasaste de Equilibrado a `Descontrolado`, la capa de estado altera *en vivo* las animaciones, cambia de inmediato los colores base de la app, inyecta las alertas del coach y activa la auto-defensa al unísono, controlando estrictamente cada píxel que ve el usuario en tiempo real sin cálculos redundantes en la UI.

---

## 🚀 Despliegue Rápido
Desarrollado en `Flutter 3.x`.

### Pre-Requisitos
1. Flutter SDK instalado en Windows/Mac/Linux.
2. Android Toolchain o Xcode configurado.

### Cómo inyectarlo a la vida
```bash
flutter clean
flutter pub get
flutter run
```

*Nota para Web:* La aplicación está adaptada para ejecutarse con almacenamiento volátil (`SharedPreferences`) en Chrome (`kIsWeb`) y no morirá, aunque se recomienda apuntar siempre al emulador o dispositivo nativo físico para gozar de los motores hápticos reales y el reconocimiento del micrófono nativo.

---
*Hecho por y para quienes necesitan que su dinero les hable claro.*

*drive apk=https://drive.google.com/file/d/193NjwJzsuDNcn46GA8Sm26DM6pDdnlkb/view*
