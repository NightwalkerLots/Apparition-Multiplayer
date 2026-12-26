PopulateBulletMenu(menu, player)
{
    switch(menu)
    {
        case "Bullet Menu":
            if(!IsDefined(player.ShootableModel))
                player.ShootableModel = "defaultvehicle";

            self addMenu("Bullet Menu");
                self addOpt("Reset", ::ResetBullet, player);
                self addOpt("Projectiles", ::newMenu, "Weapon Projectiles");
                self addOpt("Effects", ::newMenu, "Bullet Effects");
                self addOpt("Spawnables", ::newMenu, "Bullet Spawnables");
                self addOpt("Explosive Bullets", ::newMenu, "Explosive Bullets");
                self addOptBool(player.ExplodingCars, "Exploding Cars", ::ExplodingCars, player);
                self addOptBool(player.ShootableModels, "Shootable Models", ::ShootableModels, player);
                if(IsDefined(level.menu_models))
                {
                    models = Array(player.ShootableModel);
                    for(a = 0; a < level.menu_models.size; a++)
                    {
                        if(level.menu_models[a] != player.ShootableModel)
                            models[models.size] = level.menu_models[a];
                    }

                    sliderIndex = self.menuStructure.size;
                    self addOptSlider("Model", ::SetShootableModel, models, player);
                    menu = self isInQuickMenu() ? self.currentMenuQM : self.currentMenu;
                    self.menuSlider[menu][sliderIndex] = 0;
                }
        break;
        
        case "Weapon Projectiles":
            if(!IsDefined(player.ProjectileMultiplier))
                player.ProjectileMultiplier = 1;
            
            if(!IsDefined(player.ProjectileSpreadMultiplier))
                player.ProjectileSpreadMultiplier = 5;
            
            self addMenu("Projectiles");
                self addOpt("Weapon Projectile", ::newMenu, "Weapon Projectile");
                self addOptIncSlider("Projectile Multiplier", ::ProjectileMultiplier, 1, 1, 5, 1, player);
                self addOptIncSlider("Spread Multiplier", ::ProjectileSpreadMultiplier, 1, 5, 50, 1, player);
            break;
        
        case "Weapon Projectile":
            weaponsVar = Array("weapon_assault", "weapon_smg", "weapon_lmg", "weapon_sniper", "weapon_cqb", "weapon_pistol", "weapon_launcher", "weapon_knife", "hero", "weapon_special");
            specials = Array("hunter_rocket_turret_player", "flak_drone_rocket", "helicopter_gunner_turret_rockets", "remote_missile_missile", "remote_missile_bomblet");
            specialsName = Array("Hunter Rocket", "Flak Drone Rocket", "Helicopter Gunner Rockets", "Remote Missile", "Remote Missile Bomblet");

            self addMenu("Weapon Projectile");

                for(a = 0; a < specials.size; a++)
                    self addOpt(specialsName[a], ::BulletProjectile, GetWeapon(specials[a]), "Projectile", player);

                foreach(index, var in weaponsVar)
                {
                    for(a = 0; a < 148; a++)
                    {
                        if(StatsTableType(a) != var || var == "weapon_knife")
                            continue;
                        
                        raw = GetWeapon(StatsTableRaw(a));
                        localized = StatsTableLocalized(a);

                        if(raw.name == "none" || IsSubStr(raw.name, "_dw") || IsSubStr(raw.name, "_null") || var == "hero" && (raw.name == "hero_gravityspikes" || raw.name == "hero_armblade"))
                            continue;
                        
                        self addOpt(localized, ::BulletProjectile, raw, "Projectile", player);
                    }
                }
            break;
        
        case "Bullet Effects":
            self addMenu("Effects");

                for(a = 0; a < level.menuFX.size; a++)
                    self addOpt(CleanString(level.menuFX[a]), ::BulletProjectile, level.menuFX[a], "Effect", player);
            break;
        
        case "Bullet Spawnables":
            self addMenu("Spawnables");

                if(IsDefined(level.menu_models) && level.menu_models.size)
                {
                    for(a = 0; a < level.menu_models.size; a++)
                        self addOpt(CleanString(level.menu_models[a]), ::BulletProjectile, level.menu_models[a], "Spawnable", player);
                }
            break;
        
        case "Explosive Bullets":
            if(!IsDefined(player.ExplosiveBulletsRange))
                player.ExplosiveBulletsRange = 250;
            
            if(!IsDefined(player.ExplosiveBulletsDamage))
                player.ExplosiveBulletsDamage = 100;
            
            self addMenu("Explosive Bullets");
                self addOptBool(player.ExplosiveBullets, "Explosive Bullets", ::ExplosiveBullets, player);
                self addOptBool(player.ExplosiveBulletEffect, "Explosive Bullets Effect", ::ExplosiveBulletEffect, player);
                self addOptIncSlider("Explosive Bullet Range", ::ExplosiveBulletRange, 25, 250, 500, 25, player);
                self addOptIncSlider("Explosive Bullet Damage", ::ExplosiveBulletDamage, 25, 100, 500, 25, player);
            break;
    }
}

BulletProjectile(projectile, type, player)
{
    ResetBullet(player);
    player notify("endProjectile");
    player endon("endProjectile");
    player endon("disconnect");
    level endon("Kill_All_Active_Threads");

    if(!IsDefined(player.ProjectileSpreadMultiplier))
        player.ProjectileSpreadMultiplier = 1;
    

    while(1)
    {
        player waittill("weapon_fired");

        start = player GetWeaponMuzzlePoint();

        if(!IsDefined(start) || !IsVec(start))
            start = player GetEye();
        
        switch(type)
        {
            case "Projectile":
                for(a = 0; a < player.ProjectileMultiplier; a++)
                    MagicBullet(projectile, start, BulletTrace(start, start + vectorScale(AnglesToForward(player GetPlayerAngles()), 100), 0, undefined)["position"] + (RandomFloatRange((-1 * player.ProjectileSpreadMultiplier), player.ProjectileSpreadMultiplier), RandomFloatRange((-1 * player.ProjectileSpreadMultiplier), player.ProjectileSpreadMultiplier), RandomFloatRange((-1 * player.ProjectileSpreadMultiplier), player.ProjectileSpreadMultiplier)), player);
                break;
            
            case "Equipment":
                for(a = 0; a < player.ProjectileMultiplier; a++)
                    player MagicGrenadeType(projectile, start, VectorScale(VectorNormalize(AnglesToForward(player GetPlayerAngles())), 5000) + (RandomFloatRange((-1 * player.ProjectileSpreadMultiplier), player.ProjectileSpreadMultiplier), RandomFloatRange((-1 * player.ProjectileSpreadMultiplier), player.ProjectileSpreadMultiplier), RandomFloatRange((-1 * player.ProjectileSpreadMultiplier), player.ProjectileSpreadMultiplier)), 1);
                break;
            
            case "Spawnable":
                bspawn = SpawnScriptModel(player TraceBullet(), projectile);

                if(IsDefined(bspawn))
                {
                    bspawn NotSolid();
                    bspawn thread deleteAfter(5);
                }
                break;
            
            case "Effect":
                PlayFX(level._effect[projectile], player TraceBullet());
                break;
            
            default:
                break;
        }
    }
}

ProjectileMultiplier(multiplier, player)
{
    player.ProjectileMultiplier = multiplier;
}

ProjectileSpreadMultiplier(multiplier, player)
{
    player.ProjectileSpreadMultiplier = multiplier;
}

ExplosiveBullets(player)
{
    player.ExplosiveBullets = BoolVar(player.ExplosiveBullets);

    if(Is_True(player.ExplosiveBullets))
    {
        player endon("disconnect");
        player endon("EndExplosiveBullets");
        level endon("Kill_All_Active_Threads");

        CheckActiveThreads();

        while(Is_True(player.ExplosiveBullets))
        {
            player waittill("weapon_fired");
            
            RadiusDamage(player TraceBullet(), player.ExplosiveBulletsRange, player.ExplosiveBulletsDamage, player.ExplosiveBulletsDamage, player);

            if(Is_True(player.ExplosiveBulletEffect))
                PlayFX(level._effect["rcbombexplosion"], player TraceBullet());
        }
    }
    else
    {
        player notify("EndExplosiveBullets");
        player.ExplosiveBullets = false;
        SetThreadInactive();
    }
}

ExplosiveBulletDamage(num, player)
{
    player.ExplosiveBulletsDamage = num;
}

ExplosiveBulletRange(num, player)
{
    player.ExplosiveBulletsRange = num;
}

ExplosiveBulletEffect(player)
{
    player.ExplosiveBulletEffect = !Is_True(player.ExplosiveBulletEffect);
}

SetShootableModel(model, player)
{
    player.ShootableModel = model;
}

ShootableModels(player = self)
{
    player endon("disconnect");
    player.ShootableModels = BoolVar(player.ShootableModels);

    if(Is_True(player.ShootableModels))
    {
        player IPrintLnBold("^2Shootable models enabled");
        player notify("EndShootableModels");
        player endon("EndShootableModels");
        level endon("Kill_All_Active_Threads");

        while(Is_True(player.ShootableModels))
        {
            player waittill("weapon_fired");

            if(!IsAlive(player))
                continue;

            angles = player GetPlayerAngles();
            direction = AnglesToForward(angles);
            start = player GetWeaponMuzzlePoint();
            if(!IsDefined(start) || !IsVec(start))
                start = player GetEye();

            start += VectorScale(direction, 20);
            projectile = SpawnScriptModel(start, player.ShootableModel, angles);
            if(!IsDefined(projectile))
            {
                player.ShootableModels = false;
                player notify("EndShootableModels");
                return player IPrintLnBold("^1Unable to spawn shootable model");
            }

            RegisterShootableModel(projectile);
            projectile SetScale(0.2);
            projectile NotSolid();
            projectile thread MoveShootableModel(player, direction);
        }
    }
    else
    {
        player notify("EndShootableModels");
    }
}

RegisterShootableModel(projectile)
{
    if(!IsDefined(level.ShootableModelProjectiles))
        level.ShootableModelProjectiles = [];

    activeProjectiles = [];
    foreach(existingProjectile in level.ShootableModelProjectiles)
    {
        if(IsDefined(existingProjectile))
            activeProjectiles[activeProjectiles.size] = existingProjectile;
    }

    level.ShootableModelProjectiles = activeProjectiles;
    while(level.ShootableModelProjectiles.size >= 10)
    {
        oldestProjectile = level.ShootableModelProjectiles[0];
        level.ShootableModelProjectiles = ArrayRemove(level.ShootableModelProjectiles, oldestProjectile);

        if(IsDefined(oldestProjectile))
            oldestProjectile Delete();
    }

    level.ShootableModelProjectiles[level.ShootableModelProjectiles.size] = projectile;
}

MoveShootableModel(owner, direction)
{
    speed = 1250;
    collisionRadiusSqr = 3600;
    lifetime = 0;

    while(IsDefined(owner) && Is_True(owner.ShootableModels) && IsDefined(self) && lifetime < 5)
    {
        previousOrigin = self.origin;
        nextOrigin = previousOrigin + VectorScale(direction, speed * 0.05);
        trace = BulletTrace(previousOrigin, nextOrigin, 0, owner);
        hitPosition = undefined;

        foreach(target in GetPlayers())
        {
            if(!IsDefined(target) || !IsPlayer(target) || !IsAlive(target) || target == owner)
                continue;

            segment = nextOrigin - previousOrigin;
            segmentLengthSqr = VectorDot(segment, segment);
            projection = VectorDot(target.origin - previousOrigin, segment) / segmentLengthSqr;
            if(projection < 0)
                projection = 0;
            else if(projection > 1)
                projection = 1;

            closestPoint = previousOrigin + VectorScale(segment, projection);
            if(DistanceSquared(target.origin, closestPoint) <= collisionRadiusSqr)
            {
                hitPosition = closestPoint;
                break;
            }
        }

        if(IsDefined(hitPosition) || trace["fraction"] < 1)
        {
            self Delete();
            return;
        }

        self.origin = nextOrigin;
        wait 0.05;
        lifetime += 0.05;
    }

    if(IsDefined(self))
        self Delete();
}

ExplodingCars(player = self)
{
    player endon("disconnect");
    player.ExplodingCars = BoolVar(player.ExplodingCars);

    if(Is_True(player.ExplodingCars))
    {
        player notify("EndExplodingCars");
        player endon("EndExplodingCars");
        level endon("Kill_All_Active_Threads");

        while(Is_True(player.ExplodingCars))
        {
            player waittill("weapon_fired");

            if(!IsAlive(player))
                continue;

            angles = player GetPlayerAngles();
            direction = AnglesToForward(angles);
            start = player GetWeaponMuzzlePoint();
            if(!IsDefined(start) || !IsVec(start))
                start = player GetEye();

            start += VectorScale(direction, 80);
            car = SpawnScriptModel(start, "defaultvehicle", (angles[0], angles[1], 0));
            if(!IsDefined(car))
                continue;

            car SetScale(0.5);
            car NotSolid();
            car thread MoveExplodingCar(player, direction);
        }
    }
    else
    {
        player notify("EndExplodingCars");
    }
}

MoveExplodingCar(owner, direction)
{
    speed = 1150;
    collisionRadiusSqr = 10000;
    lifetime = 0;

    while(IsDefined(owner) && Is_True(owner.ExplodingCars) && IsDefined(self) && lifetime < 6)
    {
        previousOrigin = self.origin;
        nextOrigin = previousOrigin + VectorScale(direction, speed * 0.05);
        segment = nextOrigin - previousOrigin;
        segmentLengthSqr = VectorDot(segment, segment);
        hitPosition = undefined;

        foreach(target in GetPlayers())
        {
            if(!IsDefined(target) || !IsPlayer(target) || !IsAlive(target))
                continue;

            if(target == owner)
                continue;

            if(Is_True(level.teamBased) && IsDefined(target.pers["team"]) && IsDefined(owner.pers["team"]) && target.pers["team"] == owner.pers["team"])
                continue;

            projection = VectorDot(target.origin - previousOrigin, segment) / segmentLengthSqr;
            if(projection < 0)
                projection = 0;
            else if(projection > 1)
                projection = 1;

            closestPoint = previousOrigin + VectorScale(segment, projection);
            if(DistanceSquared(target.origin, closestPoint) <= collisionRadiusSqr)
            {
                hitPosition = closestPoint;
                break;
            }
        }

        if(IsDefined(hitPosition))
        {
            self.origin = hitPosition;
            foreach(target in GetPlayers())
            {
                if(!IsDefined(target) || !IsPlayer(target) || !IsAlive(target) || DistanceSquared(target.origin, hitPosition) > 250000)
                    continue;

                target DoDamage(1000, target.origin, owner, self, "none", "MOD_UNKNOWN");
            }

            PlayFX(level._effect["rcbombexplosion"], hitPosition);
            PlayFX(level._effect["rcbombexplosion"], hitPosition);
            self Delete();
            return;
        }

        self.origin = nextOrigin;
        wait 0.05;
        lifetime += 0.05;
    }

    if(IsDefined(self))
        self Delete();
}

ResetBullet(player)
{
    player notify("endProjectile");
    player.ExplosiveBullets = false;
    player notify("EndExplosiveBullets");
    player.ShootableModels = false;
    player notify("EndShootableModels");
    player.ExplodingCars = false;
    player notify("EndExplodingCars");
}
