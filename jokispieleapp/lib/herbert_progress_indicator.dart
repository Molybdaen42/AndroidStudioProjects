import 'package:flutter/material.dart';
import 'dart:math' as math;

class HerbertCircularProgressIndicator extends StatefulWidget {
  HerbertCircularProgressIndicator({Key? key}) : super(key: key);

  @override
  _HerbertCircularProgressIndicatorState createState() => new _HerbertCircularProgressIndicatorState();

}

class _HerbertCircularProgressIndicatorState extends State<HerbertCircularProgressIndicator> with SingleTickerProviderStateMixin {
  late Animation<double> _angleAnimation;
  late AnimationController _controller;


  @override
  void initState() {
    super.initState();

    _controller = new AnimationController(
        duration: const Duration(milliseconds: 2000), vsync: this);
    _angleAnimation = new Tween(begin: 0.0, end: 360.0).animate(_controller)
      ..addListener(() {
        setState(() {
          // the state that has changed here is the animation object’s value
        });
      });

    _angleAnimation.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reverse();
      } else if (status == AnimationStatus.dismissed) {
        _controller.forward();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return new SizedBox(
      height: 50,width: 50,
      child: _buildAnimation(),
    );
  }

  Widget _buildAnimation() {
    double circleWidth = 30.0;
    Widget circles = new Container(
      width: circleWidth * 2.0,
      height: circleWidth * 2.0,
      child: const Image(image: AssetImage('assets/Herbert.jpg'),fit: BoxFit.fitWidth),
    );

    double angleInDegrees = _angleAnimation.value;
    return new Transform.rotate(
      angle: angleInDegrees / 360 * 2 * math.pi,
      child: new Container(
        child: circles,
      ),
    );
  }
}



class HerbertLinearProgressIndicator extends StatefulWidget {
  HerbertLinearProgressIndicator({Key? key}) : super(key: key);
  @override
  _HerbertLinearProgressIndicatorState createState() => new _HerbertLinearProgressIndicatorState();
}

class _HerbertLinearProgressIndicatorState extends State<HerbertLinearProgressIndicator> with SingleTickerProviderStateMixin {
  late Animation<double> _widthAnimation;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = new AnimationController(
        duration: const Duration(milliseconds: 1500), vsync: this);
    _widthAnimation = new Tween(begin: 0.0, end: 100.0).animate(_controller)
      ..addListener(() {
        setState(() {
          // the state that has changed here is the animation object’s value
        });
      });

    _widthAnimation.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reverse();
      } else if (status == AnimationStatus.dismissed) {
        _controller.forward();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints boxConstraints) {
      return new SizedBox(
        height: 15,
        child: _buildAnimation(boxConstraints.maxWidth),
      );
    });
  }

  Widget _buildAnimation(double maxWidth) {
    double widthInPercent = _widthAnimation.value;
    return Container(
      color: Colors.teal,
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          new Transform.translate(
            offset: Offset.fromDirection(0,widthInPercent / 100 * maxWidth),
            child: const Image(image: AssetImage('assets/Herbert.jpg'),fit: BoxFit.fitWidth),
          ),
        ],
      ),
    );
  }
}