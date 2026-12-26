class_name GrowLampe
extends Resource

@export var name:= "Lampe"
@export var ppf:= 400.0
@export var watt:= 400
@export var waerme:= 7.5
@export var guete:= 1.0
@export var breite:= 0.0
@export var dimmbar:= false
@export var farbe:= Color(1, 0.85, 0.6)
## Echte Größe der leuchtenden Fläche in Metern. Null heißt: wie bisher als Punkt mit
## Unschärfe (breite). Mit Größe rechnet der Raum jede Stelle der Lampe einzeln und
## spiegelt das Licht an den Zeltwänden.
@export var masse:= Vector2.ZERO
