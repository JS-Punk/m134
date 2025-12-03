class M134DTFire extends KFFire;

var() class<M134DTHeater> Heaterclass;
var	M134DTHeater	Heater;
var Actor HeaterA;

simulated function HandleRecoil(float Rec)
{
	local rotator NewRecoilRotation;
	local KFPlayerController KFPC;
	local KFPawn KFPwn;
	local vector AdjustedVelocity;
	local float AdjustedSpeed;

    if( Instigator != none )
    {
		KFPC = KFPlayerController(Instigator.Controller);
		KFPwn = KFPawn(Instigator);
	}

    if( KFPC == none || KFPwn == none )
    	return;

	if( !KFPC.bFreeCamera )
	{
    	if( Weapon.GetFireMode(0).bIsFiring || (DeagleAltFire(Weapon.GetFireMode(1))!=none
    	 && DeagleAltFire(Weapon.GetFireMode(1)).bIsFiring) )
    	{
          	NewRecoilRotation.Pitch = RandRange( maxVerticalRecoilAngle * 0.5, maxVerticalRecoilAngle );
         	NewRecoilRotation.Yaw = RandRange( maxHorizontalRecoilAngle * 0.5, maxHorizontalRecoilAngle );

          	if( !bRecoilRightOnly )
          	{
                if( Rand( 2 ) == 1 )
                 	NewRecoilRotation.Yaw *= -1;
            }

    	    if( RecoilVelocityScale > 0 )
    	    {
                if( Weapon.Owner != none && Weapon.Owner.Physics == PHYS_Falling &&
                    Weapon.Owner.PhysicsVolume.Gravity.Z > class'PhysicsVolume'.default.Gravity.Z )
                {
                    AdjustedVelocity = Weapon.Owner.Velocity;
                    // Ignore Z velocity in low grav so we don't get massive recoil
                    AdjustedVelocity.Z = 0;
                    AdjustedSpeed = VSize(AdjustedVelocity);
                    //log("AdjustedSpeed = "$AdjustedSpeed$" scale = "$(AdjustedSpeed* RecoilVelocityScale * 0.5));

                    // Reduce the falling recoil in low grav
                    NewRecoilRotation.Pitch += (AdjustedSpeed* RecoilVelocityScale * 0.5);
            	    NewRecoilRotation.Yaw += (AdjustedSpeed* RecoilVelocityScale * 0.5);
        	    }
        	    else
        	    {
                    //log("Velocity = "$VSize(Weapon.Owner.Velocity)$" scale = "$(VSize(Weapon.Owner.Velocity)* RecoilVelocityScale));
                    NewRecoilRotation.Pitch += (VSize(Weapon.Owner.Velocity)* RecoilVelocityScale);
            	    NewRecoilRotation.Yaw += (VSize(Weapon.Owner.Velocity)* RecoilVelocityScale);
        	    }
    	    }
    	    NewRecoilRotation.Pitch += (Instigator.HealthMax / Instigator.Health * 5);
    	    NewRecoilRotation.Yaw += (Instigator.HealthMax / Instigator.Health * 5);
    	    NewRecoilRotation *= Rec;

			if(!KFPawn(Instigator).bIsCrouched)
				KFPC.SetRecoil(NewRecoilRotation,RecoilRate / (default.FireRate/FireRate));
			else
				KFPC.SetRecoil(NewRecoilRotation,0 / (default.FireRate/FireRate));
    	}
 	}
}

simulated function bool AllowFire()
{
	if(KFWeapon(Weapon).bIsReloading)
		return false;
	if(KFPawn(Instigator).SecondaryItem!=none)
		return false;
	if(KFPawn(Instigator).bThrowingNade)
		return false;

	if(KFWeapon(Weapon).MagAmmoRemaining < 1)
	{
    	if( Level.TimeSeconds - LastClickTime>FireRate )
    	{
    		LastClickTime = Level.TimeSeconds;
    	}

		return false;
	}

	return super(WeaponFire).AllowFire();
}


/*


simulated function bool AllowFire()
{
	if(KFWeapon(Weapon).bIsReloading)
		return false;
	if(KFPawn(Instigator).SecondaryItem!=none)
		return false;
	if(KFPawn(Instigator).bThrowingNade)
		return false;
	if(M134DT(Weapon).HeatLevel>0.95)
		return false;
	if(KFWeapon(Weapon).MagAmmoRemaining < 1)
	{
		if( Level.TimeSeconds - LastClickTime>FireRate )
			LastClickTime = Level.TimeSeconds;

		return false;
	}
	return Super.AllowFire();
}
*/
simulated function DestroyEffects()
{
	Super.DestroyEffects();
	if (Heater != None)
		Heater.Destroy();
}

defaultproperties
{
     Heaterclass=class'serverperks.M134DTHeater'
     FireAimedAnim="Fire_Iron"
     RecoilRate=0.049000
     maxVerticalRecoilAngle=250
     maxHorizontalRecoilAngle=125
     ShellEjectclass=class'ROEffects.KFShellEjectAK'
     ShellEjectBoneName="ShellEjector"
     StereoFireSound=Sound'Floor_Of_Dead_Weapons_SN.M134.Shoot1'
     DamageType=class'KFMod.DamTypeM134DT'
     DamageMin=250
     DamageMax=250
     Momentum=8500.000000
     bPawnRapidFireAnim=true
     TransientSoundVolume=4.800000
     FireLoopAnim="Fire_Loop"
     FireEndAnim="Fire_End"
     TweenTime=0.025000
     FireSound=Sound'Floor_Of_Dead_Weapons_SN.M134.Shoot1'
     FireForce="AssaultRifleFire"
     FireRate=0.026000
     Ammoclass=class'serverperks.M134DTAmmo'
     AmmoPerFire=1
     ShakeRotMag=(X=50.000000,Y=50.000000,Z=300.000000)
     ShakeRotRate=(X=7500.000000,Y=7500.000000,Z=7500.000000)
     ShakeRotTime=0.650000
     ShakeOffsetMag=(X=6.000000,Y=3.000000,Z=7.500000)
     ShakeOffsetRate=(X=1000.000000,Y=1000.000000,Z=1000.000000)
     ShakeOffsetTime=1.150000
     BotRefireRate=0.990000
     FlashEmitterclass=class'ROEffects.MuzzleFlash1stSTG'
     aimerror=42.000000
     Spread=0.227500
     SpreadStyle=SS_Random
}
