import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hawahawa/constants/visual_constants.dart';
import 'package:hawahawa/widgets/celestial_widgets.dart';
import 'package:hawahawa/widgets/particle_system.dart';

/// Complete layered weather scene renderer
/// Implements 320x426 pixel-perfect rendering with dynamic tinting
class WeatherSceneRenderer extends ConsumerStatefulWidget {
  final VisualWeatherState weatherState;
  final bool isZenMode;
  final DateTime? sunrise;
  final DateTime? sunset;

  const WeatherSceneRenderer({
    super.key,
    required this.weatherState,
    required this.isZenMode,
    this.sunrise,
    this.sunset,
  });

  @override
  ConsumerState<WeatherSceneRenderer> createState() =>
      _WeatherSceneRendererState();
}

class _WeatherSceneRendererState extends ConsumerState<WeatherSceneRenderer>
    with SingleTickerProviderStateMixin {
  late ParticleSystem _particleSystem;
  late AnimationController _windController;
  bool _showLightning = false;

  @override
  void initState() {
    super.initState();

    // Initialize particle system based on weather condition
    _particleSystem = ParticleSystem(
      type: _getParticleType(widget.weatherState.condition),
      windSpeed: widget.weatherState.windSpeed,
      intensity: widget.weatherState.intensity,
      canvasWidth: CanvasConfig.canvasWidth,
      canvasHeight: CanvasConfig.canvasHeight,
    );

    // Wind animation controller for cloud movement
    _windController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    // Lightning effect for storms
    if (widget.weatherState.condition == WeatherCondition.stormy) {
      _startLightningEffect();
    }
  }

  void _startLightningEffect() {
    Future.doWhile(() async {
      if (!mounted ||
          widget.weatherState.condition != WeatherCondition.stormy) {
        return false;
      }
      await Future.delayed(const Duration(milliseconds: 100));
      setState(() => _showLightning = true);
      await Future.delayed(const Duration(milliseconds: 50));
      setState(() => _showLightning = false);
      await Future.delayed(const Duration(seconds: 3));
      return true;
    });
  }

  ParticleType _getParticleType(WeatherCondition condition) {
    switch (condition) {
      case WeatherCondition.rainy:
      case WeatherCondition.stormy:
        return ParticleType.rain;
      case WeatherCondition.snowy:
        return ParticleType.snow;
      default:
        return ParticleType.smoke;
    }
  }

  /// Get seasonal ground tint color
  Color _getGroundTint() {
    final month = DateTime.now().month;

    if (widget.weatherState.isDay) {
      // Seasonal summer/winter tinting
      if (month >= 3 && month <= 9) {
        // Spring/Summer/Early Fall
        return AppColors.groundSummer;
      } else if (month >= 11 || month <= 2) {
        // Winter
        return AppColors.groundWinter;
      } else {
        // Fall
        return AppColors.groundAutumn;
      }
    } else {
      return AppColors.groundNight;
    }
  }

  @override
  void dispose() {
    _windController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CanvasConfig.canvasWidth,
      height: CanvasConfig.canvasHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Layer 1: Sky Gradient
          _buildSkyLayer(),

          // Layer 2: Background Mountains (Grayscale)
          _buildMountainsLayer(),

          // Layer 3: Celestial Bodies
          _buildCelestialLayer(),

          // Layer 4: Clouds with Wind Movement
          _buildCloudsLayer(),

          // Layer 5: Fog
          _buildFogLayer(),

          // Layer 6: Precipitation & Effects
          _buildPrecipitationLayer(),

          // Layer 7: Foreground (Branches & Leaves)
          _buildForegroundLayer(),

          // Lightning Flash (if active)
          if (_showLightning) _buildLightningLayer(),
        ],
      ),
    );
  }

  /// Layer 1: Dynamic sky gradient
  Widget _buildSkyLayer() {
    return Container(
      width: CanvasConfig.canvasWidth,
      height: CanvasConfig.canvasHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            widget.weatherState.skyGradientTop,
            widget.weatherState.skyGradientBottom,
          ],
          stops: const [0.0, 1.0],
        ),
      ),
    );
  }

  /// Layer 2: Background scenery (mountains and ground with tinting)
  Widget _buildMountainsLayer() {
    return SizedBox(
      width: CanvasConfig.canvasWidth,
      height: CanvasConfig.canvasHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Back mountains (grayscale)
          Image.asset(
            'assets/sprites/Mountain_Back.png',
            width: CanvasConfig.canvasWidth,
            height: CanvasConfig.canvasHeight,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.none,
            color: Colors.grey,
            colorBlendMode: BlendMode.multiply,
          ),

          // Front mountains (grayscale)
          Image.asset(
            'assets/sprites/Mountain_Front.png',
            width: CanvasConfig.canvasWidth,
            height: CanvasConfig.canvasHeight,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.none,
            color: Colors.grey,
            colorBlendMode: BlendMode.multiply,
          ),

          // Ground layer with seasonal tint
          ColorFiltered(
            colorFilter: ColorFilter.mode(_getGroundTint(), BlendMode.modulate),
            child: Image.asset(
              'assets/sprites/Ground.png',
              width: CanvasConfig.canvasWidth,
              height: CanvasConfig.canvasHeight,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.none,
            ),
          ),
        ],
      ),
    );
  }

  /// Layer 3: Sun or Moon based on time
  Widget _buildCelestialLayer() {
    if (!widget.weatherState.isDay) {
      // Night - show moon
      final sunrise = widget.sunrise ?? DateTime.now();
      final sunset =
          widget.sunset ?? DateTime.now().add(const Duration(hours: 12));
      final moonPos = CelestialPosition.moonFromTime(
        time: DateTime.now(),
        sunrise: sunrise,
        sunset: sunset,
      );

      return MoonWidget(
        position: Offset(moonPos.x, moonPos.y),
        radius: moonPos.radius,
      );
    } else {
      // Day - show sun
      final sunrise = widget.sunrise ?? DateTime.now();
      final sunset =
          widget.sunset ?? DateTime.now().add(const Duration(hours: 12));
      final sunPos = CelestialPosition.sunFromTime(
        time: DateTime.now(),
        sunrise: sunrise,
        sunset: sunset,
      );

      return SunWidget(
        position: Offset(sunPos.x, sunPos.y),
        radius: sunPos.radius,
      );
    }
  }

  /// Layer 4: Clouds with wind-based offset
  Widget _buildCloudsLayer() {
    return AnimatedBuilder(
      animation: _windController,
      builder: (context, child) {
        final windOffset =
            _windController.value * CanvasConfig.canvasWidth * 2 -
            CanvasConfig.canvasWidth;
        final cloudOpacity = widget.weatherState.cloudCover;

        return Stack(
          children: [
            // Light clouds (lower cloud cover)
            Transform.translate(
              offset: Offset(windOffset % CanvasConfig.canvasWidth, 0),
              child: Opacity(
                opacity: cloudOpacity * 0.6,
                child: Image.asset(
                  'assets/sprites/Back_Leaves.png',
                  width: CanvasConfig.canvasWidth,
                  height: CanvasConfig.canvasHeight,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                ),
              ),
            ),

            // Medium clouds
            Transform.translate(
              offset: Offset((-windOffset * 1.5) % CanvasConfig.canvasWidth, 0),
              child: Opacity(
                opacity: cloudOpacity * 0.8,
                child: Image.asset(
                  'assets/sprites/Cloud.png',
                  width: CanvasConfig.canvasWidth,
                  height: CanvasConfig.canvasHeight,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Layer 5: Fog based on visibility
  Widget _buildFogLayer() {
    // Fog opacity inversely proportional to visibility
    // visibility 0-100 km: 100 km = clear (opacity 0), 0 km = maximum fog (opacity 1)
    final fogOpacity =
        1.0 - (widget.weatherState.visibility / 100.0).clamp(0.0, 1.0);

    return Positioned.fill(
      child: Opacity(
        opacity: fogOpacity,
        child: Container(color: AppColors.fogGray.withValues(alpha: 0.4)),
      ),
    );
  }

  /// Layer 6: Precipitation and weather effects
  Widget _buildPrecipitationLayer() {
    // Only show particles if weather requires it
    if (widget.weatherState.condition != WeatherCondition.rainy &&
        widget.weatherState.condition != WeatherCondition.snowy &&
        widget.weatherState.condition != WeatherCondition.stormy) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: CustomPaint(
        painter: ParticleSystemPainter(_particleSystem),
      ),
    );
  }

  /// Layer 7: Foreground branches and leaves (native color - exception)
  Widget _buildForegroundLayer() {
    return Stack(
      children: [
        // Front leaves overlay
        Opacity(
          opacity: 0.6,
          child: Image.asset(
            'assets/sprites/Front_Leaves.png',
            width: CanvasConfig.canvasWidth,
            height: CanvasConfig.canvasHeight,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.none,
          ),
        ),

        // Main branch (left side - native green color)
        Image.asset(
          'assets/sprites/Branch.png',
          width: CanvasConfig.canvasWidth,
          height: CanvasConfig.canvasHeight,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.none,
        ),

        // Snow on leaves (if snowing)
        if (widget.weatherState.condition == WeatherCondition.snowy)
          Image.asset(
            'assets/sprites/Snow_On_Leaves.png',
            width: CanvasConfig.canvasWidth,
            height: CanvasConfig.canvasHeight,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.none,
          ),
      ],
    );
  }

  /// Lightning flash overlay
  Widget _buildLightningLayer() {
    return Container(
      width: CanvasConfig.canvasWidth,
      height: CanvasConfig.canvasHeight,
      color: Colors.white.withValues(alpha: 0.4),
    );
  }
}

/// Wrapper for zen mode support
class WeatherScene extends ConsumerWidget {
  final VisualWeatherState weatherState;
  final DateTime? sunrise;
  final DateTime? sunset;

  const WeatherScene({
    super.key,
    required this.weatherState,
    this.sunrise,
    this.sunset,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // In a real app, you'd get zen mode from a provider:
    // final isZenMode = ref.watch(zenModeProvider);

    return Container(
      width: CanvasConfig.canvasWidth,
      height: CanvasConfig.canvasHeight,
      color: AppColors.uiBackground,
      child: WeatherSceneRenderer(
        weatherState: weatherState,
        isZenMode: false, // Replace with actual zen mode state
        sunrise: sunrise,
        sunset: sunset,
      ),
    );
  }
}
