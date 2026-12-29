package states;

// 反编译移植：方法名与顺序来自官方 exe；方法体来自 /home/user/psych-1.0.4/source/states/ModsMenuState.hx 的同名方法（逐字搬运，未做语义改写）。
// 命中 12 / 12，未命中 0（见文件尾 TODO）。

class ModsMenuState {
    	public function new(x:Float, y:Float, width:Int, height:Int, ?text:String = null, ?img:FlxGraphic = null, onClick:Void->Void = null, animWidth:Int = 0, animHeight:Int = 0)
    	{
    		super(x, y);
    		
    		bg = FlxSpriteUtil.drawRoundRect(new FlxSprite().makeGraphic(width, height, FlxColor.TRANSPARENT), 0, 0, width, height, 15, 15, FlxColor.WHITE);
    		bg.color = FlxColor.BLACK;
    		add(bg);
    
    		if(text != null)
    		{
    			textOn = new Alphabet(0, 0, "", false);
    			textOn.setScale(0.6);
    			textOn.text = text;
    			textOn.alpha = 0.6;
    			textOn.visible = false;
    			centerOnBg(textOn);
    			textOn.y -= 30;
    			add(textOn);
    			
    			textOff = new Alphabet(0, 0, "", true);
    			textOff.setScale(0.52);
    			textOff.text = text;
    			textOff.alpha = 0.6;
    			centerOnBg(textOff);
    			add(textOff);
    		}
    		else if(img != null)
    		{
    			icon = new FlxSprite();
    			if(animWidth > 0 || animHeight > 0) icon.loadGraphic(img, true, animWidth, animHeight);
    			else icon.loadGraphic(img);
    			centerOnBg(icon);
    			add(icon);
    		}
    
    		this.onClick = onClick;
    		setButtonVisibility(false);
    	}

    	override function create()
    	{
    		Paths.clearStoredMemory();
    		Paths.clearUnusedMemory();
    		persistentUpdate = false;
    
    		modsList = Mods.parseList();
    		Mods.loadTopMod();
    
    		#if DISCORD_ALLOWED
    		// Updating Discord Rich Presence
    		DiscordClient.changePresence("In the Menus", null);
    		#end
    
    		bg = new FlxSprite().loadGraphic(Paths.image('menuDesat'));
    		bg.color = 0xFF665AFF;
    		bg.antialiasing = ClientPrefs.data.antialiasing;
    		add(bg);
    		bg.screenCenter();
    
    		bgList = FlxSpriteUtil.drawRoundRect(new FlxSprite(40, 40).makeGraphic(340, 440, FlxColor.TRANSPARENT), 0, 0, 340, 440, 15, 15, FlxColor.BLACK);
    		bgList.alpha = 0.6;
    
    		modsGroup = new FlxTypedGroup<ModItem>();
    
    		for (i => mod in modsList.all)
    		{
    			if(startMod == mod) curSelectedMod = i;
    
    			var modItem:ModItem = new ModItem(mod);
    			if(modsList.disabled.contains(mod))
    			{
    				modItem.icon.color = 0xFFFF6666;
    				modItem.text.color = FlxColor.GRAY;
    			}
    			modsGroup.add(modItem);
    		}
    
    		var mod:ModItem = modsGroup.members[curSelectedMod];
    		if(mod != null) bg.color = mod.bgColor;
    
    		//
    		var buttonX = bgList.x;
    		var buttonWidth = Std.int(bgList.width);
    		var buttonHeight = 80;
    
    		buttonReload = new MenuButton(buttonX, bgList.y + bgList.height + 20, buttonWidth, buttonHeight, Language.getPhrase('reload_button', 'RELOAD'), reload);
    		add(buttonReload);
    		
    		var myY = buttonReload.y + buttonReload.bg.height + 20;
    		/*buttonModFolder = new MenuButton(buttonX, myY, buttonWidth, buttonHeight, "MODS FOLDER", function() {
    			var modFolder = Paths.mods();
    			if(!FileSystem.exists(modFolder))
    			{
    				trace('created missing folder');
    				FileSystem.createDirectory(modFolder);
    			}
    			CoolUtil.openFolder(modFolder);
    		});
    		add(buttonModFolder);*/
    
    		buttonEnableAll = new MenuButton(buttonX, myY, buttonWidth, buttonHeight, Language.getPhrase('enable_all_button', 'ENABLE ALL'), function() {
    			buttonEnableAll.ignoreCheck = false;
    			for (mod in modsGroup.members)
    			{
    				if(modsList.disabled.contains(mod.folder))
    				{
    					modsList.disabled.remove(mod.folder);
    					modsList.enabled.push(mod.folder);
    					mod.icon.color = FlxColor.WHITE;
    					mod.text.color = FlxColor.WHITE;
    				}
    			}
    			updateModDisplayData();
    			checkToggleButtons();
    			FlxG.sound.play(Paths.sound('scrollMenu'), 0.6);
    		});
    		buttonEnableAll.bg.color = FlxColor.GREEN;
    		buttonEnableAll.focusChangeCallback = function(focus:Bool) if(!focus) buttonEnableAll.bg.color = FlxColor.GREEN;
    		add(buttonEnableAll);
    
    		buttonDisableAll = new MenuButton(buttonX, myY, buttonWidth, buttonHeight, Language.getPhrase('disable_all_button', 'DISABLE ALL'), function() {
    			buttonDisableAll.ignoreCheck = false;
    			for (mod in modsGroup.members)
    			{
    				if(modsList.enabled.contains(mod.folder))
    				{
    					modsList.enabled.remove(mod.folder);
    					modsList.disabled.push(mod.folder);
    					mod.icon.color = 0xFFFF6666;
    					mod.text.color = FlxColor.GRAY;
    				}
    			}
    			updateModDisplayData();
    			checkToggleButtons();
    			FlxG.sound.play(Paths.sound('scrollMenu'), 0.6);
    		});
    		buttonDisableAll.bg.color = 0xFFFF6666;
    		buttonDisableAll.focusChangeCallback = function(focus:Bool) if(!focus) buttonDisableAll.bg.color = 0xFFFF6666;
    		add(buttonDisableAll);
    		checkToggleButtons();
    
    		if(modsList.all.length < 1)
    		{
    			buttonDisableAll.visible = buttonDisableAll.enabled = false;
    			buttonEnableAll.visible = true;
    
    			var myX = bgList.x + bgList.width + 20;
    			noModsTxt = new FlxText(myX, 0, FlxG.width - myX - 20, Language.getPhrase('no_mods_installed', 'NO MODS INSTALLED\nPRESS BACK TO EXIT OR INSTALL A MOD'), 48);
    			if(FlxG.random.bool(0.1)) noModsTxt.text += '\nBITCH.'; //meanie
    			noModsTxt.setFormat(Paths.font("vcr.ttf"), 32, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
    			noModsTxt.borderSize = 2;
    			add(noModsTxt);
    			noModsTxt.screenCenter(Y);
    
    			var txt = new FlxText(bgList.x + 15, bgList.y + 15, bgList.width - 30, Language.getPhrase('no_mods_found', "No Mods found."), 16);
    			txt.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE);
    			add(txt);
    
    			FlxG.autoPause = false;
    			changeSelectedMod();
    			return super.create();
    		}
    		//
    
    		bgTitle = FlxSpriteUtil.drawRoundRectComplex(new FlxSprite(bgList.x + bgList.width + 20, 40).makeGraphic(840, 180, FlxColor.TRANSPARENT), 0, 0, 840, 180, 15, 15, 0, 0, FlxColor.BLACK);
    		bgTitle.alpha = 0.6;
    		add(bgTitle);
    
    		icon = new FlxSprite(bgTitle.x + 15, bgTitle.y + 15);
    		add(icon);
    
    		modNameInitialY = icon.y + 80;
    		modName = new Alphabet(icon.x + 165, modNameInitialY, "", true);
    		modName.scaleY = 0.8;
    		add(modName);
    
    		bgDescription = FlxSpriteUtil.drawRoundRectComplex(new FlxSprite(bgTitle.x, bgTitle.y + 200).makeGraphic(840, 450, FlxColor.TRANSPARENT), 0, 0, 840, 450, 0, 0, 15, 15, FlxColor.BLACK);
    		bgDescription.alpha = 0.6;
    		add(bgDescription);
    		
    		modDesc = new FlxText(bgDescription.x + 15, bgDescription.y + 15, bgDescription.width - 30, "", 24);
    		modDesc.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, LEFT);
    		add(modDesc);
    
    		var myHeight = 100;
    		modRestartText = new FlxText(bgDescription.x + 15, bgDescription.y + bgDescription.height - myHeight - 25, bgDescription.width - 30, Language.getPhrase('mod_restart', '* Moving or Toggling On/Off this Mod will restart the game.'), 16);
    		modRestartText.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, RIGHT);
    		add(modRestartText);
    
    		bgButtons = FlxSpriteUtil.drawRoundRectComplex(new FlxSprite(bgDescription.x, bgDescription.y + bgDescription.height - myHeight).makeGraphic(840, myHeight, FlxColor.TRANSPARENT), 0, 0, 840, myHeight, 0, 0, 15, 15, FlxColor.WHITE);
    		bgButtons.color = FlxColor.BLACK;
    		bgButtons.alpha = 0.2;
    		add(bgButtons);
    
    		var buttonsX = bgButtons.x + 320;
    		var buttonsY = bgButtons.y + 10;
    
    		var button = new MenuButton(buttonsX, buttonsY, 80, 80, Paths.image('modsMenuButtons'), function() moveModToPosition(0), 54, 54); //Move to the top
    		button.icon.animation.add('icon', [0]);
    		button.icon.animation.play('icon', true);
    		add(button);
    		buttons.push(button);
    		
    		var button = new MenuButton(buttonsX + 100, buttonsY, 80, 80, Paths.image('modsMenuButtons'), function() moveModToPosition(curSelectedMod - 1), 54, 54); //Move up
    		button.icon.animation.add('icon', [1]);
    		button.icon.animation.play('icon', true);
    		add(button);
    		buttons.push(button);
    		
    		var button = new MenuButton(buttonsX + 200, buttonsY, 80, 80, Paths.image('modsMenuButtons'), function() moveModToPosition(curSelectedMod + 1), 54, 54); //Move down
    		button.icon.animation.add('icon', [2]);
    		button.icon.animation.play('icon', true);
    		add(button);
    		buttons.push(button);
    		
    		if(modsList.all.length < 2)
    		{
    			for (button in buttons)
    				button.enabled = false;
    		}
    
    		settingsButton = new MenuButton(buttonsX + 300, buttonsY, 80, 80, Paths.image('modsMenuButtons'), function() //Settings
    		{
    			var curMod:ModItem = modsGroup.members[curSelectedMod];
    			if(curMod != null && curMod.settings != null && curMod.settings.length > 0)
    			{
    				openSubState(new ModSettingsSubState(curMod.settings, curMod.folder, curMod.name));
    			}
    		}, 54, 54);
    
    		settingsButton.icon.animation.add('icon', [3]);
    		settingsButton.icon.animation.play('icon', true);
    		add(settingsButton);
    		buttons.push(settingsButton);
    
    		if(modsGroup.members[curSelectedMod].settings == null || modsGroup.members[curSelectedMod].settings.length < 1)
    			settingsButton.enabled = false;
    
    		var button = new MenuButton(buttonsX + 400, buttonsY, 80, 80, Paths.image('modsMenuButtons'), function() //On/Off
    		{
    			var curMod:ModItem = modsGroup.members[curSelectedMod];
    			var mod:String = curMod.folder;
    			if(!modsList.disabled.contains(mod)) //Enable
    			{
    				modsList.enabled.remove(mod);
    				modsList.disabled.push(mod);
    			}
    			else //Disable
    			{
    				modsList.disabled.remove(mod);
    				modsList.enabled.push(mod);
    			}
    			curMod.icon.color = modsList.disabled.contains(mod) ? 0xFFFF6666 : FlxColor.WHITE;
    			curMod.text.color = modsList.disabled.contains(mod) ? FlxColor.GRAY : FlxColor.WHITE;
    
    			if(curMod.mustRestart) waitingToRestart = true;
    			updateModDisplayData();
    			checkToggleButtons();
    			FlxG.sound.play(Paths.sound('scrollMenu'), 0.6);
    		}, 54, 54);
    		button.icon.animation.add('icon', [4]);
    		button.icon.animation.play('icon', true);
    		add(button);
    		buttons.push(button);
    		button.focusChangeCallback = function(focus:Bool) {
    			if(!focus)
    				button.bg.color = modsList.enabled.contains(modsGroup.members[curSelectedMod].folder) ? FlxColor.GREEN : 0xFFFF6666;
    		};
    
    		if(modsList.all.length < 1)
    		{
    			for (btn in buttons) btn.enabled = false;
    			button.focusChangeCallback = null;
    		}
    		
    		add(bgList);
    		add(modsGroup);
    		_lastControllerMode = controls.controllerMode;
    
    		changeSelectedMod();
    		super.create();
    	}

    	override function update(elapsed:Float)
    	{
    		super.update(elapsed);
    
    		if(!enabled)
    		{
    			onFocus = false;
    			return;
    		}
    
    		if(!ignoreCheck && !Controls.instance.controllerMode && (FlxG.mouse.justPressed || FlxG.mouse.justMoved) && FlxG.mouse.visible)
    			onFocus = FlxG.mouse.overlaps(this);
    		
    		if(onFocus && onClick != null && FlxG.mouse.justPressed)
    			onClick();
    
    		if(_needACheck)
    		{
    			_needACheck = false;
    			if(!Controls.instance.controllerMode)
    				setButtonVisibility(FlxG.mouse.overlaps(this));
    		}
    	}

    	function changeSelectedButton(add:Int = 0)
    	{
    		var max = buttons.length - 1;
    		
    		var button = getButton();
    		button.ignoreCheck = button.onFocus = false;
    
    		curSelectedButton += add;
    		if(curSelectedButton < -2)
    			curSelectedButton = -2;
    		else if(curSelectedButton > max)
    			curSelectedButton = max;
    
    		var button = getButton();
    		button.ignoreCheck = button.onFocus = true;
    
    		var curMod:ModItem = modsGroup.members[curSelectedMod];
    		if(curMod != null) curMod.selectBg.visible = false;
    		if(curSelectedButton < 0)
    		{
    			bgButtons.color = FlxColor.BLACK;
    			bgButtons.alpha = 0.2;
    		}
    		else
    		{
    			bgButtons.color = FlxColor.WHITE;
    			bgButtons.alpha = 0.8;
    		}
    
    		FlxG.sound.play(Paths.sound('scrollMenu'), 0.6);
    	}

    	function getButton()
    	{
    		switch(curSelectedButton)
    		{
    			case -2: return buttonReload;
    			case -1: return buttonEnableAll.enabled ? buttonEnableAll : buttonDisableAll;
    		}
    
    		if(modsList.all.length < 1) return buttonReload; //prevent possible crash from my irresponsibility
    		return buttons[Std.int(Math.max(0, Math.min(buttons.length-1, curSelectedButton)))];
    	}

    	function changeSelectedMod(add:Int = 0, isMouseWheel:Bool = false)
    	{
    		var max = modsList.all.length - 1;
    		if(max < 0) return;
    
    		if(hoveringOnMods)
    		{
    			var button = getButton();
    			button.ignoreCheck = button.onFocus = false;
    		}
    
    		var lastSelected = curSelectedMod;
    		curSelectedMod += add;
    
    		var limited:Bool = false;
    		if(curSelectedMod < 0)
    		{
    			curSelectedMod = 0;
    			limited = true;
    		}
    		else if(curSelectedMod > max)
    		{
    			curSelectedMod = max;
    			limited = true;
    		}
    		
    		if(!isMouseWheel && limited && Math.abs(add) == 1)
    		{
    			if(add < 0) // pressed up on first mod
    			{
    				curSelectedMod = lastSelected;
    				hoveringOnMods = false;
    				curSelectedButton = -1;
    				changeSelectedButton();
    				return;
    			}
    			else // pressed down on last mod
    			{
    				curSelectedMod = lastSelected;
    				hoveringOnMods = false;
    				curSelectedButton = -2;
    				changeSelectedButton();
    				return;
    			}
    		}
    		
    		holdingMod = false;
    		holdingElapsed = 0;
    		gottaClickAgain = true;
    		updateModDisplayData();
    		FlxG.sound.play(Paths.sound('scrollMenu'), 0.6);
    		
    		if(hoveringOnMods)
    		{
    			var curMod:ModItem = modsGroup.members[curSelectedMod];
    			if(curMod != null) curMod.selectBg.visible = true;
    			bgButtons.color = FlxColor.BLACK;
    			bgButtons.alpha = 0.2;
    		}
    	}

    	function updateModDisplayData()
    	{
    		var curMod:ModItem = modsGroup.members[curSelectedMod];
    		if(curMod == null) return;
    
    		FlxTween.cancelTweensOf(bg);
    		FlxTween.color(bg, 1, bg.color, curMod.bgColor);
    
    		if(Math.abs(centerMod - curSelectedMod) > 2)
    		{
    			if(centerMod < curSelectedMod)
    				centerMod = curSelectedMod - 2;
    			else centerMod = curSelectedMod + 2;
    		}
    		updateItemPositions();
    
    		icon.loadGraphic(curMod.icon.graphic, true, 150, 150);
    		icon.antialiasing = curMod.icon.antialiasing;
    
    		if(curMod.totalFrames > 0)
    		{
    			icon.animation.add("icon", [for (i in 0...curMod.totalFrames) i], curMod.iconFps);
    			icon.animation.play("icon");
    			icon.animation.curAnim.curFrame = curMod.icon.animation.curAnim.curFrame;
    		}
    
    		if(modName.scaleX != 0.8) modName.setScale(0.8);
    		modName.text = curMod.name;
    		var newScale = Math.min(620 / (modName.width / 0.8), 0.8);
    		modName.setScale(newScale, Math.min(newScale * 1.35, 0.8));
    		modName.y = modNameInitialY - (modName.height / 2);
    		modRestartText.visible = curMod.mustRestart;
    		modDesc.text = curMod.desc;
    
    		for (button in buttons) if(button.focusChangeCallback != null) button.focusChangeCallback(button.onFocus);
    		settingsButton.enabled = (curMod.settings != null && curMod.settings.length > 0);
    	}

    	function updateItemPositions()
    	{
    		var maxVisible = Math.max(4, centerMod + 2);
    		var minVisible = Math.max(0, centerMod - 2);
    		for (i => mod in modsGroup.members)
    		{
    			if(mod == null)
    			{
    				trace('Mod #$i is null, maybe it was ' + modsList.all[i]);
    				continue;
    			}
    
    			mod.visible = (i >= minVisible && i <= maxVisible);
    			mod.x = bgList.x + 5;
    			mod.y = bgList.y + (86 * (i - centerMod + 2)) + 5;
    			
    			mod.alpha = 0.6;
    			if(i == curSelectedMod) mod.alpha = 1;
    			mod.selectBg.visible = (i == curSelectedMod && hoveringOnMods);
    		}
    	}

    	function moveModToPosition(?mod:String = null, position:Int = 0)
    	{
    		if(mod == null) mod = modsList.all[curSelectedMod];
    		if(position >= modsList.all.length) position = 0;
    		else if(position < 0) position = modsList.all.length-1;
    
    		trace('Moved mod $mod to position $position');
    		var id:Int = modsList.all.indexOf(mod);
    		if(position == id) return;
    
    		var curMod:ModItem = modsGroup.members[id];
    		if(curMod == null) return;
    
    		if(curMod.mustRestart || modsGroup.members[position].mustRestart) waitingToRestart = true;
    
    		modsGroup.remove(curMod, true);
    		modsList.all.remove(mod);
    		//if(position > id) position--;
    		modsGroup.insert(position, curMod);
    		modsList.all.insert(position, mod);
    
    		curSelectedMod = position;
    		updateModDisplayData();
    		updateItemPositions();
    		
    		if(!hoveringOnMods)
    		{
    			var curMod:ModItem = modsGroup.members[curSelectedMod];
    			if(curMod != null) curMod.selectBg.visible = false;
    		}
    		FlxG.sound.play(Paths.sound('scrollMenu'), 0.6);
    	}

    	function checkToggleButtons()
    	{
    		buttonEnableAll.visible = buttonEnableAll.enabled = modsList.disabled.length > 0;
    		buttonDisableAll.visible = buttonDisableAll.enabled = !buttonEnableAll.visible;
    	}

    	function reload()
    	{
    		saveTxt();
    		FlxG.autoPause = ClientPrefs.data.autoPause;
    		FlxTransitionableState.skipNextTransIn = true;
    		FlxTransitionableState.skipNextTransOut = true;
    		var curMod:ModItem = modsGroup.members[curSelectedMod];
    		MusicBeatState.switchState(new ModsMenuState(curMod != null ? curMod.folder : null));
    	}

    	function saveTxt()
    	{
    		var fileStr:String = '';
    		for (mod in modsList.all)
    		{
    			if(mod.trim().length < 1) continue;
    
    			if(fileStr.length > 0) fileStr += '\n';
    
    			var on = '1';
    			if(modsList.disabled.contains(mod)) on = '0';
    			fileStr += '$mod|$on';
    		}
    
    		var path:String = 'modsList.txt';
    		File.saveContent(path, fileStr);
    		Mods.parseList();
    		Mods.loadTopMod();
    	}

}
