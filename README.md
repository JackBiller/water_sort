# 🧪 Water Sort - Realistic Liquid Simulation

A high-fidelity Flutter implementation of the classic Water Sort puzzle, featuring advanced 2D fluid dynamics, precise geometric volume mapping, and a premium slender bottle design.

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)

## ✨ Features

### 💧 Realistic Liquid Physics
Unlike standard puzzle games that use simple block animations, this project implements a **Polygon-based Fluid Simulation**:
- **World-Horizontal Surface**: The liquid surface always stays perfectly level with the global horizon, regardless of the bottle's tilt.
- **Area-Based Volume Mapping**: Uses a high-precision binary search algorithm to map volume to surface height based on the exact area of the tilted internal cavity. 
- **Dynamic Spout Detection**: The pouring jet originates exactly from the intersection point of the horizontal surface and the bottle's rim lip.

### 🏺 Premium Slender Design
- **Slender Geometry**: Custom-designed bottles with a modern, slender profile.
- **Internal Cavity Clipping**: Precise clipping masks that respect wall thickness (1.5px), ensuring liquid never "leaks" through the glass walls.
- **Toroidal Rim**: A detailed glass rim that acts as the physics-based discharge point for the liquid.

### 🎨 Advanced Rendering
- **Multi-Layer Integrity**: Each color layer is rendered as a separate polygon. Lower layers remain static and horizontal while only the top layer is poured.
- **Anti-Rotation Logic**: Specialized `CustomPainter` logic that anti-rotates the canvas to draw world-horizontal elements within a rotating local frame.
- **Glossy Aesthetics**: Subtle micro-animations, glass transparency, and central "glossy core" in the pouring stream and bottles.

## 🛠️ Technical Overview

### Fluid Dynamics Algorithm
The core logic resides in `LiquidPainter` and `AnimatedPourBottle`:
1. **Coordinate Transformation**: Local coordinates are mapped to global space using a pivot at the **Rim Top Center**.
2. **Binary Search for Area**: To find the correct `Y` level for a volume `V` at angle `θ`, the system iterates until `PolygonArea(submerged_part) == V`.
3. **Anti-Rotation rendering**:
```dart
canvas.save();
canvas.translate(pivotX, pivotY);
canvas.rotate(-rotationAngle); // Align canvas with the world horizon
canvas.drawRect(Rect.fromLTRB(-width, surfaceTop, width, surfaceBottom), paint);
canvas.restore();
```

## 🚀 Getting Started

1. **Clone the repository**:
   ```bash
   git clone git@github.com:JackBiller/water_sort.git
   ```
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run the project**:
   ```bash
   flutter run -d linux
   ```

## 📂 Project Structure
- `lib/widgets/bottle_widget.dart`: Core bottle rendering and fluid physics.
- `lib/widgets/animated_pour_bottle.dart`: Coordination of the pouring animation and state transfer.
- `lib/models/bottle.dart`: Logical representation of bottle state and color stacks.

---
Developed with precision by Antigravity AI.
