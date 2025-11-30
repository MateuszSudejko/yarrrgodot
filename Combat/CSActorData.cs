using Godot;
using System;

public partial class CSActorData : Node, ICloneable
{
    public object Clone()
    {
        CSActorData copy = (CSActorData)this.MemberwiseClone();

        return copy;
    }

    [Export] public double maxHealth {get; set;} = 100.0;
    [Export] public double speed = 1.0;
    [Export] public double damage = 10.0;
    [Export] public DamageType damageType;
    [Export] public double attackSpread = 1.0;
    [Export] public double attackRange = 1.0;
    [Export] public double attackSpeed = 1.0;
    [Export] public double defense = 2.0;
    [Export] public double damageReduction = 0.0;
    [Export] public double damageThreshold = 0.0;
    [Export] public DamageType defenseType;
    [Export] public double invulnTime;
}

