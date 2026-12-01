
import 'dart:math';
import '../main.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

class SurferPlayer extends SpriteAnimationComponent
    with KeyboardHandler, CollisionCallbacks {

  // Animations for running, jumping, and sliding.
  late SpriteAnimation runAnimation;
  late SpriteAnimation jumpAnimation;
  late SpriteAnimation slideAnimation;

  // The current lane of the surfer player.
  // 0 = left, 1 = center, 2 = right.
  int currentLane = 1;

  // The width of each lane.
  final double laneWidth;

  // Variables for jumping and gravity.
  bool isFlashing = false;
  bool isJumping = false;
  bool isSliding = false;
  double gravity = 1000;
  double groundY = 0;
  double verticalVelocity = 0;
  double slideDuration = 0.8;
  double slideTimer = 0;
  final double jumpSpeed = 500;

  // STAR MODE VARIABLES
  bool isStarModeActive = false;
  double starColorTimer = 0;

  final List<Color> starColors = [
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.cyan,
    Colors.blue,
    Colors.purple,
  ];

  // SHIELD VARIABLES
  bool isShieldActive = false;

  // MAGNET VARIABLES
  bool isMagnetActive = false;
  double magnetEffectTimer = 0;

  SurferPlayer({required this.laneWidth})
      : super(
          size: Vector2(100, 140),
          anchor: Anchor.center,
          priority: 1,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    add(RectangleHitbox(
      size: Vector2(50, 70),
      position: Vector2(25, 60),
    ));

    groundY = position.y;

    final runFrames = await Future.wait([
      Sprite.load('software_surfers_player/running/run_1.png'),
      Sprite.load('software_surfers_player/running/run_2.png'),
      Sprite.load('software_surfers_player/running/run_3.png'),
      Sprite.load('software_surfers_player/running/run_4.png'),
    ]);

    runAnimation = SpriteAnimation.spriteList(
      runFrames,
      stepTime: 0.15,
      loop: true,
    );

    animation = runAnimation;

    final jumpFrames = await Future.wait([
      Sprite.load('software_surfers_player/jumping/jump_1.png'),
      Sprite.load('software_surfers_player/jumping/jump_2.png'),
      Sprite.load('software_surfers_player/jumping/jump_3.png'),
    ]);

    jumpAnimation = SpriteAnimation.spriteList(
      jumpFrames,
      stepTime: 0.15,
      loop: false,
    );

    final slideFrames = await Future.wait([
      Sprite.load('software_surfers_player/sliding/slide_1.png'),
      Sprite.load('software_surfers_player/sliding/slide_2.png'),
      Sprite.load('software_surfers_player/sliding/slide_3.png'),
    ]);

    slideAnimation = SpriteAnimation.spriteList(
      slideFrames,
      stepTime: 0.20,
      loop: false,
    );
  }

  // =========================
  // STAR MODE
  // =========================

  // Activate Star Mode.
  void activateStarMode() {
    clearPowerUpEffects();

    isStarModeActive = true;
    starColorTimer = 0;
  }

  // Deactivate Star Mode and restore normal appearance.
  void deactivateStarMode() {
    isStarModeActive = false;
    starColorTimer = 0;
    paint.colorFilter = null;
  }

  // =========================
  // SHIELD
  // =========================

  // Activate the shield.
  void activateShield() {
    clearPowerUpEffects();

    isShieldActive = true;
  }

  // Deactivate the shield.
  void deactivateShield() {
    isShieldActive = false;
  }

  // =========================
  // MAGNET
  // =========================

  // Activate the Magnet.
  void activateMagnet() {
    clearPowerUpEffects();

    isMagnetActive = true;
    magnetEffectTimer = 0;
  }

  // Deactivate the Magnet.
  void deactivateMagnet() {
    isMagnetActive = false;
    magnetEffectTimer = 0;
  }

  // Remove all active power-up visual effects.
  void clearPowerUpEffects() {
    deactivateStarMode();
    deactivateShield();
    deactivateMagnet();
  }

  // =========================
  // POWER-UP VISUAL EFFECTS
  // =========================

  @override
  void render(Canvas canvas) {

    // SHIELD VISUAL EFFECT
    if (isShieldActive) {
      final shieldCenter = Offset(
        size.x / 2,
        size.y / 2,
      );

      final shieldRadius = size.y * 0.55;

      // Transparent blue shield.
      final shieldPaint = Paint()
        ..color = Colors.cyan.withAlpha(45)
        ..style = PaintingStyle.fill;

      // Bright shield outline.
      final outlinePaint = Paint()
        ..color = Colors.cyanAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;

      // Outer shield glow.
      final glowPaint = Paint()
        ..color = Colors.cyan.withAlpha(100)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          6,
        );

      // Draw the outer glow.
      canvas.drawCircle(
        shieldCenter,
        shieldRadius,
        glowPaint,
      );

      // Draw the transparent shield.
      canvas.drawCircle(
        shieldCenter,
        shieldRadius,
        shieldPaint,
      );

      // Draw the shield outline.
      canvas.drawCircle(
        shieldCenter,
        shieldRadius,
        outlinePaint,
      );
    }

    // MAGNET VISUAL EFFECT
    if (isMagnetActive) {
      final center = Offset(
        size.x / 2,
        size.y / 2,
      );

      // Create a pulsing magnetic field.
      final pulse =
          (sin(magnetEffectTimer * 5) + 1) / 2;

      final radius = 75.0 + pulse * 20.0;

      // Inner magnetic ring.
      final magnetPaint = Paint()
        ..color = Colors.redAccent.withAlpha(150)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;

      // Outer magnetic ring.
      final outerPaint = Paint()
        ..color = Colors.redAccent.withAlpha(65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      // Draw the magnetic field.
      canvas.drawCircle(
        center,
        radius,
        magnetPaint,
      );

      canvas.drawCircle(
        center,
        radius + 15,
        outerPaint,
      );
    }

    // Draw the player.
    super.render(canvas);
  }

  // =========================
  // PLAYER MOVEMENT
  // =========================

  // Move the player one lane to the right.
  void moveRight() {
    if (currentLane < 2) {
      currentLane++;
      position.x += laneWidth;
    }
  }

  // Move the player one lane to the left.
  void moveLeft() {
    if (currentLane > 0) {
      currentLane--;
      position.x -= laneWidth;
    }
  }

  // Make the player jump.
  void jump() {
    if (!isJumping && !isSliding) {
      isJumping = true;
      verticalVelocity = -jumpSpeed;
      animation = jumpAnimation;
      MusicManager.instance.playEffect(SoundEffect.jump);
    }
  }

  // Make the player slide.
  void slide() {
    if (!isSliding && !isJumping) {
      isSliding = true;
      animation = slideAnimation;
      MusicManager.instance.playEffect(SoundEffect.slide);
    }
  }

  @override
  bool onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    if (event is KeyDownEvent) {
      if (keysPressed.contains(LogicalKeyboardKey.arrowRight)) {
        moveRight();
      } else if (
          keysPressed.contains(LogicalKeyboardKey.arrowLeft)) {
        moveLeft();
      } else if (
          keysPressed.contains(LogicalKeyboardKey.arrowUp)) {
        jump();
      } else if (
          keysPressed.contains(LogicalKeyboardKey.arrowDown)) {
        slide();
      }
    }

    return true;
  }

  @override
  void update(double dt) {
    super.update(dt);

    // STAR MODE RAINBOW EFFECT
    if (isStarModeActive) {
      starColorTimer += dt;

      final colorIndex =
          (starColorTimer * 6).floor() % starColors.length;

      paint.colorFilter = ColorFilter.mode(
        starColors[colorIndex].withAlpha(150),
        BlendMode.srcATop,
      );
    }

    // MAGNET PULSING EFFECT
    if (isMagnetActive) {
      magnetEffectTimer += dt;
    }

    // Handle jumping.
    if (isJumping) {
      verticalVelocity += gravity * dt;
      position.y += verticalVelocity * dt;

      // Check if the player has landed.
      if (position.y >= groundY) {
        position.y = groundY;
        isJumping = false;
        verticalVelocity = 0.0;
        animation = runAnimation;
      }
    }

    // Handle sliding.
    if (isSliding) {
      slideTimer += dt;

      if (slideTimer >= slideDuration) {
        isSliding = false;
        slideTimer = 0;
        animation = runAnimation;
      }
    }
  }

  // Reset the player's position and movement state.
  void resetPlayer() {
    // Remove all power-up effects.
    clearPowerUpEffects();

    // Return to the center lane.
    position.x += (1 - currentLane) * laneWidth;
    currentLane = 1;

    // Reset movement state and running animation.
    position.y = groundY;
    isJumping = false;
    isSliding = false;
    verticalVelocity = 0.0;
    slideTimer = 0;
    animation = runAnimation;
  }

  // Make the player flash when hit.
  void flashDamage() {
    // Do not trigger damage flashing while protected.
    if (isFlashing || isStarModeActive || isShieldActive) {
      return;
    }

    isFlashing = true;

    add(
      OpacityEffect.to(
        0.3,
        EffectController(
          alternate: true,
          duration: 0.1,
          repeatCount: 5,
        ),
      )..onComplete = () {
        opacity = 1.0;
        isFlashing = false;
      },
    );
  }
}
