import 'dart:math';
import 'package:flutter/material.dart';

/// Particle types for weather effects
enum ParticleType {
  rain,
  snow,
  smoke,
}

/// Particle data structure
class Particle {
  double x;
  double y;
  double speed;
  double size;
  double opacity;
  double wobble;

  Particle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    this.opacity = 1.0,
    this.wobble = 0.0,
  });
}

/// Particle system for weather effects
class ParticleSystem {
  final ParticleType type;
  final double windSpeed;
  final double intensity;
  final double canvasWidth;
  final double canvasHeight;
  final List<Particle> particles = [];
  final Random _random = Random();

  ParticleSystem({
    required this.type,
    this.windSpeed = 0.0,
    this.intensity = 1.0,
    required this.canvasWidth,
    required this.canvasHeight,
  }) {
    _initializeParticles();
  }

  void _initializeParticles() {
    int count = (intensity * 100).toInt();
    
    switch (type) {
      case ParticleType.rain:
        count = (intensity * 150).toInt();
        break;
      case ParticleType.snow:
        count = (intensity * 80).toInt();
        break;
      case ParticleType.smoke:
        count = (intensity * 50).toInt();
        break;
    }

    for (int i = 0; i < count; i++) {
      particles.add(_createParticle());
    }
  }

  Particle _createParticle() {
    switch (type) {
      case ParticleType.rain:
        return Particle(
          x: _random.nextDouble() * canvasWidth,
          y: _random.nextDouble() * canvasHeight,
          speed: 8.0 + _random.nextDouble() * 4.0,
          size: 1.5 + _random.nextDouble() * 1.0,
          opacity: 0.6 + _random.nextDouble() * 0.4,
        );
      
      case ParticleType.snow:
        return Particle(
          x: _random.nextDouble() * canvasWidth,
          y: _random.nextDouble() * canvasHeight,
          speed: 1.0 + _random.nextDouble() * 2.0,
          size: 2.0 + _random.nextDouble() * 2.0,
          opacity: 0.7 + _random.nextDouble() * 0.3,
          wobble: _random.nextDouble() * 2 * pi,
        );
      
      case ParticleType.smoke:
        return Particle(
          x: _random.nextDouble() * canvasWidth,
          y: _random.nextDouble() * canvasHeight,
          speed: 0.5 + _random.nextDouble() * 1.0,
          size: 3.0 + _random.nextDouble() * 5.0,
          opacity: 0.2 + _random.nextDouble() * 0.3,
        );
    }
  }

  void update(double dt) {
    for (var particle in particles) {
      // Update position based on type
      switch (type) {
        case ParticleType.rain:
          particle.y += particle.speed;
          particle.x += windSpeed * 0.5;
          break;
        
        case ParticleType.snow:
          particle.y += particle.speed;
          particle.wobble += dt * 2;
          particle.x += sin(particle.wobble) * 0.5 + windSpeed * 0.2;
          break;
        
        case ParticleType.smoke:
          particle.y -= particle.speed;
          particle.x += windSpeed * 0.1;
          particle.opacity -= dt * 0.1;
          break;
      }

      // Reset particles that go off screen
      if (particle.y > canvasHeight) {
        particle.y = -10;
        particle.x = _random.nextDouble() * canvasWidth;
      } else if (particle.y < -10) {
        particle.y = canvasHeight;
        particle.x = _random.nextDouble() * canvasWidth;
      }

      if (particle.x > canvasWidth) {
        particle.x = 0;
      } else if (particle.x < 0) {
        particle.x = canvasWidth;
      }

      if (type == ParticleType.smoke && particle.opacity <= 0) {
        particle.opacity = 0.2 + _random.nextDouble() * 0.3;
        particle.y = canvasHeight;
      }
    }
  }

  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (var particle in particles) {
      paint.color = _getParticleColor(particle);

      switch (type) {
        case ParticleType.rain:
          canvas.drawLine(
            Offset(particle.x, particle.y),
            Offset(particle.x, particle.y + particle.size * 3),
            paint..strokeWidth = particle.size,
          );
          break;
        
        case ParticleType.snow:
          canvas.drawCircle(
            Offset(particle.x, particle.y),
            particle.size,
            paint,
          );
          break;
        
        case ParticleType.smoke:
          canvas.drawCircle(
            Offset(particle.x, particle.y),
            particle.size,
            paint,
          );
          break;
      }
    }
  }

  Color _getParticleColor(Particle particle) {
    switch (type) {
      case ParticleType.rain:
        return Colors.blue.withOpacity(particle.opacity);
      case ParticleType.snow:
        return Colors.white.withOpacity(particle.opacity);
      case ParticleType.smoke:
        return Colors.grey.withOpacity(particle.opacity);
    }
  }
}

/// Custom painter for particle system
class ParticleSystemPainter extends CustomPainter {
  final ParticleSystem system;

  ParticleSystemPainter(this.system);

  @override
  void paint(Canvas canvas, Size size) {
    system.paint(canvas, size);
  }

  @override
  bool shouldRepaint(ParticleSystemPainter oldDelegate) => true;
}
