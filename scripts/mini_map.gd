extends Control

var player_position := Vector2.ZERO
var target_position := Vector2(-3,-5)
var route_points: Array[Vector2] = [Vector2(0,12),Vector2(0,4),Vector2(-3,-5)]

func _draw() -> void:
 draw_rect(Rect2(Vector2.ZERO,size),Color(0.025,0.04,0.055,0.92),true)
 draw_rect(Rect2(Vector2.ZERO,size),Color(0.78,0.62,0.32),false,2.0)
 var center := size * 0.5
 var scale_factor := 4.2
 for i in range(route_points.size()-1):
  var a := center + (route_points[i]-player_position)*scale_factor
  var b := center + (route_points[i+1]-player_position)*scale_factor
  draw_line(a,b,Color(0.95,0.77,0.35),3.0,true)
 var target := center + (target_position-player_position)*scale_factor
 draw_line(center,target,Color(0.95,0.77,0.35,0.8),2.0,true)
 draw_circle(target,8.0,Color(0.95,0.28,0.18))
 draw_circle(center,6.0,Color(0.25,0.82,0.52))
 draw_arc(center,9.0,0.0,TAU,24,Color.WHITE,1.5)
