PopulateModelManipulation(menu, player)
{
    switch(menu)
    {
        case "Model Manipulation":            
            if(!IsDefined(player.ModelManipulationScale))
                player.ModelManipulationScale = 1;

            self addMenu(menu);
                self addOptBool(player.ThirdPerson, "Third Person", ::ThirdPerson, player);
                self addOpt("Reset", ::ResetPlayerModel, player);
                self addOptIncSlider("Model Scale", ::SetPlayerModelScale, 0.25, player.ModelManipulationScale, 5, 0.25, player);
                self addOpt("");

                if(IsDefined(level.menu_models) && level.menu_models.size)
                {
                    for(a = 0; a < level.menu_models.size; a++)
                        self addOpt(CleanString(level.menu_models[a]), ::SetPlayerModel, level.menu_models[a], player);
                }
            break;
    }
}

ResetPlayerModel(player, clearSelection = true)
{
    if(Is_True(player.ModelManipulation))
        player.ModelManipulation = BoolVar(player.ModelManipulation);

    if(clearSelection)
        player.SelectedPlayerModel = undefined;

    if(IsDefined(player.spawnedPlayerModel))
        player.spawnedPlayerModel Delete();
    
    player Show();
}

SetPlayerModel(model, player)
{
    player endon("disconnect");
    player notify("StopSetPlayerModel");
    player endon("StopSetPlayerModel");

    if(!IsDefined(player.ModelManipulationScale))
        player.ModelManipulationScale = 1;

    player.SelectedPlayerModel = model;

    if(IsDefined(player.spawnedPlayerModel))
        player.spawnedPlayerModel Delete();

    wait 0.05;

    player.ModelManipulation = true;
    player.spawnedPlayerModel = Spawn("script_model", player.origin);
    player.spawnedPlayerModel.angles = player.angles;
    player.spawnedPlayerModel SetModel(model);
    player.spawnedPlayerModel SetScale(player.ModelManipulationScale);
    player.spawnedPlayerModel NotSolid();

    while(Is_True(player.ModelManipulation) && Is_Alive(player))
    {
        player Hide();

        if(IsDefined(player.spawnedPlayerModel))
        {
            player.spawnedPlayerModel MoveTo(player.origin, 0.1);
            player.spawnedPlayerModel RotateTo(player.angles, 0.1);
        }

        wait 0.1;
    }

    if(Is_True(player.ModelManipulation))
        player ResetPlayerModel(player, false);
}

SetPlayerModelScale(scale, player)
{
    player.ModelManipulationScale = scale;

    if(IsDefined(player.spawnedPlayerModel))
        player.spawnedPlayerModel SetScale(scale);
}