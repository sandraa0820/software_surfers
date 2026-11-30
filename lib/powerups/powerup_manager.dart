
import 'powerup_type.dart';

class PowerUpManager {
  // Only one power-up can be active at a time.
  PowerUpType? activePowerUp;

  double remainingTime = 0;

  // Power-up durations.
  static const double starModeDuration = 10.0;
  static const double magnetDuration = 10.0;

  // Check which power-up is currently active.
  bool get isStarModeActive =>
      activePowerUp == PowerUpType.speedBoost;

  bool get isShieldActive =>
      activePowerUp == PowerUpType.shield;

  bool get isMagnetActive =>
      activePowerUp == PowerUpType.magnet;

  // Activate a power-up and replace the previous one.
  void activatePowerUp(PowerUpType type) {
    reset();

    activePowerUp = type;

    switch (type) {
      case PowerUpType.speedBoost:
        remainingTime = starModeDuration;
        break;

      case PowerUpType.shield:
        remainingTime = 0;
        break;

      case PowerUpType.magnet:
        remainingTime = magnetDuration;
        break;
    }
  }

  // Activate Star Mode.
  void activateStarMode() {
    activatePowerUp(PowerUpType.speedBoost);
  }

  // Activate Shield.
  void activateShield() {
    activatePowerUp(PowerUpType.shield);
  }

  // Activate Magnet.
  void activateMagnet() {
    activatePowerUp(PowerUpType.magnet);
  }

  // Remove the shield after absorbing one hit.
  void consumeShield() {
    if (isShieldActive) {
      reset();
    }
  }

  // Update timed power-ups.
  bool update(double dt) {
    if (activePowerUp == null || isShieldActive) {
      return false;
    }

    remainingTime -= dt;

    if (remainingTime <= 0) {
      reset();
      return true;
    }

    return false;
  }

  // Clear the active power-up.
  void reset() {
    activePowerUp = null;
    remainingTime = 0;
  }
}
