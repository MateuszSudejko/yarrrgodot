class_name ActorData extends Node

func clone() -> ActorData:
	var n = ActorData.new()
	n.maxHealth = self.maxHealth 
	n.speed = self.speed 
	n.damage = self.damage 
	n.damageType = self.damageType 
	n.attackSpread = self.attackSpread 
	n.attackRange = self.attackRange 
	n.attackSpeed = self.attackSpeed 
	n.defense = self.defense 
	n.damageReduction = self.damageReduction 
	n.damageThreshold = self.damageThreshold 
	n.defenseType = self.defenseType 
	n.invulnTime = self.invulnTime 
	return n

@export var maxHealth : float = 100.0
@export var speed : float = 1.0

@export var damage : float = 10.0
@export var damageType : DamageType
@export var attackSpread : float = 1.0
@export var attackRange : float = 1.0
@export var attackSpeed : float = 1.0

@export var defense : float = 2.0
@export var damageReduction : float = 0.0
@export var damageThreshold : float = 0.0
@export var defenseType : DamageType
@export var invulnTime: float
