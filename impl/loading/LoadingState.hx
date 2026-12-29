package states.loading;

// 反编译移植：方法名与顺序来自官方 exe；方法体来自 /home/user/psych-1.0.4/source/states/LoadingState.hx 的同名方法（逐字搬运，未做语义改写）。
// 命中 8 / 33，未命中 25（见文件尾 TODO）。

class LoadingState {
    	function new(target:FlxState, stopMusic:Bool)
    	{
    		this.target = target;
    		this.stopMusic = stopMusic;
    		
    		super();
    	}

    	override function create()
    	{
    		persistentUpdate = true;
    		barGroup = new FlxSpriteGroup();
    		add(barGroup);
    
    		var barBack:FlxSprite = new FlxSprite(0, 660).makeGraphic(1, 1, FlxColor.BLACK);
    		barBack.scale.set(FlxG.width - 300, 25);
    		barBack.updateHitbox();
    		barBack.screenCenter(X);
    		barGroup.add(barBack);
    
    		bar = new FlxSprite(barBack.x + 5, barBack.y + 5).makeGraphic(1, 1, FlxColor.WHITE);
    		bar.scale.set(0, 15);
    		bar.updateHitbox();
    		barGroup.add(bar);
    		barWidth = Std.int(barBack.width - 10);
    
    		#if HSCRIPT_ALLOWED
    		if(Mods.currentModDirectory != null && Mods.currentModDirectory.trim().length > 0)
    		{
    			var scriptPath:String = 'mods/${Mods.currentModDirectory}/data/LoadingScreen.hx'; //mods/My-Mod/data/LoadingScreen.hx
    			if(FileSystem.exists(scriptPath))
    			{
    				try
    				{
    					hscript = new HScript(null, scriptPath);
    					hscript.set('getLoaded', function() return loaded);
    					hscript.set('getLoadMax', function() return loadMax);
    					hscript.set('barBack', barBack);
    					hscript.set('bar', bar);
    	
    					if(hscript.exists('onCreate'))
    					{
    						hscript.call('onCreate');
    						trace('initialized hscript interp successfully: $scriptPath');
    						return super.create();
    					}
    					else
    					{
    						trace('"$scriptPath" contains no \"onCreate" function, stopping script.');
    					}
    				}
    				catch(e:IrisError)
    				{
    					var pos:HScriptInfos = cast {fileName: scriptPath, showLine: false};
    					Iris.error(Printer.errorToString(e, false), pos);
    					var hscript:HScript = cast (Iris.instances.get(scriptPath), HScript);
    				}
    				if(hscript != null) hscript.destroy();
    				hscript = null;
    			}
    		}
    		#end
    
    		#if PSYCH_WATERMARKS // PSYCH LOADING SCREEN
    		var bg = new FlxSprite().loadGraphic(Paths.image('menuDesat'));
    		bg.antialiasing = ClientPrefs.data.antialiasing;
    		bg.setGraphicSize(Std.int(FlxG.width));
    		bg.color = 0xFFD16FFF;
    		bg.updateHitbox();
    		addBehindBar(bg);
    	
    		loadingText = new FlxText(520, 600, 400, Language.getPhrase('now_loading', 'Now Loading', ['...']), 32);
    		loadingText.setFormat(Paths.font("vcr.ttf"), 32, FlxColor.WHITE, LEFT, OUTLINE_FAST, FlxColor.BLACK);
    		loadingText.borderSize = 2;
    		addBehindBar(loadingText);
    	
    		logo = new FlxSprite(0, 0).loadGraphic(Paths.image('loading_screen/icon'));
    		logo.antialiasing = ClientPrefs.data.antialiasing;
    		logo.scale.set(0.75, 0.75);
    		logo.updateHitbox();
    		logo.screenCenter();
    		logo.x -= 50;
    		logo.y -= 40;
    		addBehindBar(logo);
    
    		#else // BASE GAME LOADING SCREEN
    		var bg = new FlxSprite().makeGraphic(1, 1, 0xFFCAFF4D);
    		bg.scale.set(FlxG.width, FlxG.height);
    		bg.updateHitbox();
    		bg.screenCenter();
    		addBehindBar(bg);
    
    		funkay = new FlxSprite(0, 0).loadGraphic(Paths.image('funkay'));
    		funkay.antialiasing = ClientPrefs.data.antialiasing;
    		funkay.setGraphicSize(0, FlxG.height);
    		funkay.updateHitbox();
    		addBehindBar(funkay);
    		#end
    		super.create();
    
    		if (stateChangeDelay <= 0 && checkLoaded())
    		{
    			dontUpdate = true;
    			onLoad();
    		}
    	}

    	override function update(elapsed:Float)
    	{
    		super.update(elapsed);
    		if (dontUpdate) return;
    
    		if (!transitioning)
    		{
    			if (!finishedLoading && checkLoaded())
    			{
    				if(stateChangeDelay <= 0)
    				{
    					transitioning = true;
    					onLoad();
    					return;
    				}
    				else stateChangeDelay = Math.max(0, stateChangeDelay - elapsed);
    			}
    			intendedPercent = loaded / loadMax;
    		}
    
    		if (curPercent != intendedPercent)
    		{
    			if (Math.abs(curPercent - intendedPercent) < 0.001) curPercent = intendedPercent;
    			else curPercent = FlxMath.lerp(intendedPercent, curPercent, Math.exp(-elapsed * 15));
    
    			bar.scale.x = barWidth * curPercent;
    			bar.updateHitbox();
    		}
    		
    		#if HSCRIPT_ALLOWED
    		if(hscript != null)
    		{
    			if(hscript.exists('onUpdate')) hscript.call('onUpdate', [elapsed]);
    			return;
    		}
    		#end
    
    		#if PSYCH_WATERMARKS // PSYCH LOADING SCREEN
    		timePassed += elapsed;
    		shakeFl += elapsed * 3000;
    		var dots:String = '';
    		switch(Math.floor(timePassed % 1 * 3))
    		{
    			case 0:
    				dots = '.';
    			case 1:
    				dots = '..';
    			case 2:
    				dots = '...';
    		}
    		loadingText.text = Language.getPhrase('now_loading', 'Now Loading{1}', [dots]);
    
    		if(!spawnedPessy)
    		{
    			if(!transitioning && controls.ACCEPT)
    			{
    				shakeMult = 1;
    				FlxG.sound.play(Paths.sound('cancelMenu'));
    				pressedTimes++;
    			}
    			shakeMult = Math.max(0, shakeMult - elapsed * 5);
    			logo.offset.x = Math.sin(shakeFl * Math.PI / 180) * shakeMult * 100;
    
    			if(pressedTimes >= 5)
    			{
    				FlxG.camera.fade(0xAAFFFFFF, 0.5, true);
    				logo.visible = false;
    				spawnedPessy = true;
    				stateChangeDelay = 5;
    				FlxG.sound.play(Paths.sound('secret'));
    
    				pessy = new FlxSprite(700, 140);
    				pessy.frames = Paths.getSparrowAtlas('loading_screen/pessy');
    				pessy.animation.addByPrefix('run', 'run', 24, true);
    				pessy.animation.addByPrefix('spin', 'spin', 24, true);
    				pessy.antialiasing = ClientPrefs.data.antialiasing;
    				pessy.flipX = (logo.offset.x > 0);
    				pessy.visible = false;
    
    				new FlxTimer().start(0.01, function(tmr:FlxTimer) {
    					pessy.x = FlxG.width + 200;
    					pessy.velocity.x = -1100;
    					if(pessy.flipX)
    					{
    						pessy.x = -pessy.width - 200;
    						pessy.velocity.x *= -1;
    					}
    		
    					pessy.visible = true;
    					pessy.animation.play('run', true);
    					#if ACHIEVEMENTS_ALLOWED Achievements.unlock('pessy_easter_egg'); #end
    					
    					insert(members.indexOf(loadingText), pessy);
    				});
    			}
    		}
    		else if(!isSpinning && (pessy.flipX && pessy.x > FlxG.width) || (!pessy.flipX && pessy.x < -pessy.width))
    		{
    			isSpinning = true;
    			pessy.animation.play('spin', true);
    			pessy.flipX = false;
    			pessy.x = 500;
    			pessy.y = FlxG.height + 500;
    			pessy.velocity.x = 0;
    			FlxTween.tween(pessy, {y: 10}, 0.65, {ease: FlxEase.quadOut});
    		}
    		#end
    	}

    	function onLoad()
    	{
    		_loaded();
    
    		if (stopMusic && FlxG.sound.music != null)
    			FlxG.sound.music.stop();
    
    		FlxG.camera.visible = false;
    		MusicBeatState.switchState(target);
    		transitioning = true;
    		finishedLoading = true;
    	}

    	inline static public function loadAndSwitchState(target:FlxState, stopMusic = false, intrusive:Bool = true)
    		MusicBeatState.switchState(getNextState(target, stopMusic, intrusive));
    	
    	var target:FlxState = null;
    	var stopMusic:Bool = false;
    	var dontUpdate:Bool = false;
    
    	var barGroup:FlxSpriteGroup;
    	var bar:FlxSprite;
    	var barWidth:Int = 0;
    	var intendedPercent:Float = 0;
    	var curPercent:Float = 0;
    	var stateChangeDelay:Float = 0;
    
    	#if PSYCH_WATERMARKS
    	var logo:FlxSprite;
    	var pessy:FlxSprite;
    	var loadingText:FlxText;
    
    	var timePassed:Float;
    	var shakeFl:Float;
    	var shakeMult:Float = 0;
    	
    	var isSpinning:Bool = false;
    	var spawnedPessy:Bool = false;
    	var pressedTimes:Int = 0;
    	#else
    	var funkay:FlxSprite;
    	#end
    
    	#if HSCRIPT_ALLOWED
    	var hscript:HScript;
    	#end
    	override function create()
    	{
    		persistentUpdate = true;
    		barGroup = new FlxSpriteGroup();
    		add(barGroup);
    
    		var barBack:FlxSprite = new FlxSprite(0, 660).makeGraphic(1, 1, FlxColor.BLACK);
    		barBack.scale.set(FlxG.width - 300, 25);
    		barBack.updateHitbox();
    		barBack.screenCenter(X);
    		barGroup.add(barBack);
    
    		bar = new FlxSprite(barBack.x + 5, barBack.y + 5).makeGraphic(1, 1, FlxColor.WHITE);
    		bar.scale.set(0, 15);
    		bar.updateHitbox();
    		barGroup.add(bar);
    		barWidth = Std.int(barBack.width - 10);
    
    		#if HSCRIPT_ALLOWED
    		if(Mods.currentModDirectory != null && Mods.currentModDirectory.trim().length > 0)
    		{
    			var scriptPath:String = 'mods/${Mods.currentModDirectory}/data/LoadingScreen.hx'; //mods/My-Mod/data/LoadingScreen.hx
    			if(FileSystem.exists(scriptPath))
    			{
    				try
    				{
    					hscript = new HScript(null, scriptPath);
    					hscript.set('getLoaded', function() return loaded);
    					hscript.set('getLoadMax', function() return loadMax);
    					hscript.set('barBack', barBack);
    					hscript.set('bar', bar);
    	
    					if(hscript.exists('onCreate'))
    					{
    						hscript.call('onCreate');
    						trace('initialized hscript interp successfully: $scriptPath');
    						return super.create();
    					}
    					else
    					{
    						trace('"$scriptPath" contains no \"onCreate" function, stopping script.');
    					}
    				}
    				catch(e:IrisError)
    				{
    					var pos:HScriptInfos = cast {fileName: scriptPath, showLine: false};
    					Iris.error(Printer.errorToString(e, false), pos);
    					var hscript:HScript = cast (Iris.instances.get(scriptPath), HScript);
    				}
    				if(hscript != null) hscript.destroy();
    				hscript = null;
    			}
    		}
    		#end
    
    		#if PSYCH_WATERMARKS // PSYCH LOADING SCREEN
    		var bg = new FlxSprite().loadGraphic(Paths.image('menuDesat'));
    		bg.antialiasing = ClientPrefs.data.antialiasing;
    		bg.setGraphicSize(Std.int(FlxG.width));
    		bg.color = 0xFFD16FFF;
    		bg.updateHitbox();
    		addBehindBar(bg);
    	
    		loadingText = new FlxText(520, 600, 400, Language.getPhrase('now_loading', 'Now Loading', ['...']), 32);
    		loadingText.setFormat(Paths.font("vcr.ttf"), 32, FlxColor.WHITE, LEFT, OUTLINE_FAST, FlxColor.BLACK);
    		loadingText.borderSize = 2;
    		addBehindBar(loadingText);
    	
    		logo = new FlxSprite(0, 0).loadGraphic(Paths.image('loading_screen/icon'));
    		logo.antialiasing = ClientPrefs.data.antialiasing;
    		logo.scale.set(0.75, 0.75);
    		logo.updateHitbox();
    		logo.screenCenter();
    		logo.x -= 50;
    		logo.y -= 40;
    		addBehindBar(logo);
    
    		#else // BASE GAME LOADING SCREEN
    		var bg = new FlxSprite().makeGraphic(1, 1, 0xFFCAFF4D);
    		bg.scale.set(FlxG.width, FlxG.height);
    		bg.updateHitbox();
    		bg.screenCenter();
    		addBehindBar(bg);
    
    		funkay = new FlxSprite(0, 0).loadGraphic(Paths.image('funkay'));
    		funkay.antialiasing = ClientPrefs.data.antialiasing;
    		funkay.setGraphicSize(0, FlxG.height);
    		funkay.updateHitbox();
    		addBehindBar(funkay);
    		#end
    		super.create();
    
    		if (stateChangeDelay <= 0 && checkLoaded())
    		{
    			dontUpdate = true;
    			onLoad();
    		}
    	}

    	public static function loadNextDirectory()
    	{
    		var directory:String = 'shared';
    		var weekDir:String = StageData.forceNextDirectory;
    		StageData.forceNextDirectory = null;
    
    		if (weekDir != null && weekDir.length > 0 && weekDir != '') directory = weekDir;
    
    		Paths.setCurrentLevel(directory);
    		trace('Setting asset folder to ' + directory);
    	}

    	static function getNextState(target:FlxState, stopMusic = false, intrusive:Bool = true):FlxState
    	{
    		#if !SHOW_LOADING_SCREEN
    		intrusive = false;
    		#end
    
    		LoadingState.isIntrusive = intrusive;
    		_startPool();
    		loadNextDirectory();
    
    		if(intrusive)
    			return new LoadingState(target, stopMusic);
    		
    		if (stopMusic && FlxG.sound.music != null)
    			FlxG.sound.music.stop();
    
    		while(true)
    		{
    			if(checkLoaded())
    			{
    				_loaded();
    				break;
    			}
    			else Sys.sleep(0.001);
    		}
    		return target;
    	}

    	public static function prepareToSong()
    	{
    		if(PlayState.SONG == null)
    		{
    			imagesToPrepare = [];
    			soundsToPrepare = [];
    			musicToPrepare = [];
    			songsToPrepare = [];
    			loaded = 0;
    			loadMax = 0;
    			initialThreadCompleted = true;
    			isIntrusive = false;
    			return;
    		}
    
    		_startPool();
    		imagesToPrepare = [];
    		soundsToPrepare = [];
    		musicToPrepare = [];
    		songsToPrepare = [];
    
    		initialThreadCompleted = false;
    		var threadsCompleted:Int = 0;
    		var threadsMax:Int = 0;
    		function completedThread()
    		{
    			threadsCompleted++;
    			if(threadsCompleted == threadsMax)
    			{
    				clearInvalids();
    				startThreads();
    				initialThreadCompleted = true;
    			}
    		}
    
    		var song:SwagSong = PlayState.SONG;
    		var folder:String = Paths.formatToSongPath(Song.loadedSongName);
    		new Future<Bool>(() -> {
    			// LOAD NOTE IMAGE
    			var noteSkin:String = Note.defaultNoteSkin;
    			if(PlayState.SONG.arrowSkin != null && PlayState.SONG.arrowSkin.length > 1) noteSkin = PlayState.SONG.arrowSkin;
    	
    			var customSkin:String = noteSkin + Note.getNoteSkinPostfix();
    			if(Paths.fileExists('images/$customSkin.png', IMAGE)) noteSkin = customSkin;
    			imagesToPrepare.push(noteSkin);
    			//
    
    			// LOAD NOTE SPLASH IMAGE
    			var noteSplash:String = NoteSplash.defaultNoteSplash;
    			if(PlayState.SONG.splashSkin != null && PlayState.SONG.splashSkin.length > 0) noteSplash = PlayState.SONG.splashSkin;
    			else noteSplash += NoteSplash.getSplashSkinPostfix();
    			imagesToPrepare.push(noteSplash);
    
    			try
    			{
    				var path:String = Paths.json('$folder/preload');
    				var json:Dynamic = null;
    
    				#if MODS_ALLOWED
    				var moddyFile:String = Paths.modsJson('$folder/preload');
    				if (FileSystem.exists(moddyFile)) json = Json.parse(File.getContent(moddyFile));
    				else json = Json.parse(File.getContent(path));
    				#else
    				json = Json.parse(Assets.getText(path));
    				#end
    
    				if(json != null)
    				{
    					var imgs:Array<String> = [];
    					var snds:Array<String> = [];
    					var mscs:Array<String> = [];
    					for (asset in Reflect.fields(json))
    					{
    						var filters:Int = Reflect.field(json, asset);
    						var asset:String = asset.trim();
    
    						if(filters < 0 || StageData.validateVisibility(filters))
    						{
    							if(asset.startsWith('images/'))
    								imgs.push(asset.substr('images/'.length));
    							else if(asset.startsWith('sounds/'))
    								snds.push(asset.substr('sounds/'.length));
    							else if(asset.startsWith('music/'))
    								mscs.push(asset.substr('music/'.length));
    						}
    					}
    					prepare(imgs, snds, mscs);
    				}
    			}
    			catch(e:Dynamic) {}
    			return true;
    		}, isIntrusive)
    		.then((_) -> new Future<Bool>(() -> {
    			if (song.stage == null || song.stage.length < 1)
    				song.stage = StageData.vanillaSongStage(folder);
    
    			var stageData:StageFile = StageData.getStageFile(song.stage);
    			if (stageData != null)
    			{
    				var imgs:Array<String> = [];
    				var snds:Array<String> = [];
    				var mscs:Array<String> = [];
    				if(stageData.preload != null)
    				{
    					for (asset in Reflect.fields(stageData.preload))
    					{
    						var filters:Int = Reflect.field(stageData.preload, asset);
    						var asset:String = asset.trim();
    
    						if(filters < 0 || StageData.validateVisibility(filters))
    						{
    							if(asset.startsWith('images/'))
    								imgs.push(asset.substr('images/'.length));
    							else if(asset.startsWith('sounds/'))
    								snds.push(asset.substr('sounds/'.length));
    							else if(asset.startsWith('music/'))
    								mscs.push(asset.substr('music/'.length));
    						}
    					}
    				}
    				
    				if (stageData.objects != null)
    				{
    					for (sprite in stageData.objects)
    					{
    						if(sprite.type == 'sprite' || sprite.type == 'animatedSprite')
    							if((sprite.filters < 0 || StageData.validateVisibility(sprite.filters)) && !imgs.contains(sprite.image))
    								imgs.push(sprite.image);
    					}
    				}
    				prepare(imgs, snds, mscs);
    			}
    
    			songsToPrepare.push('$folder/Inst');
    
    			var player1:String = song.player1;
    			var player2:String = song.player2;
    			var gfVersion:String = song.gfVersion;
    			var prefixVocals:String = song.needsVoices ? '$folder/Voices' : null;
    			if (gfVersion == null) gfVersion = 'gf';
    
    			dontPreloadDefaultVoices = false;
    			preloadCharacter(player1, prefixVocals);
    			if (!dontPreloadDefaultVoices && prefixVocals != null)
    			{
    				if(Paths.fileExists('$prefixVocals-Player.${Paths.SOUND_EXT}', SOUND, false, 'songs') && Paths.fileExists('$prefixVocals-Opponent.${Paths.SOUND_EXT}', SOUND, false, 'songs'))
    				{
    					songsToPrepare.push('$prefixVocals-Player');
    					songsToPrepare.push('$prefixVocals-Opponent');
    				}
    				else if(Paths.fileExists('$prefixVocals.${Paths.SOUND_EXT}', SOUND, false, 'songs'))
    					songsToPrepare.push(prefixVocals);
    			}
    
    			if (player2 != player1)
    			{
    				threadsMax++;
    				threadPool.run(() -> {
    					try { preloadCharacter(player2, prefixVocals); } catch (e:Dynamic) {}
    					completedThread();
    				});
    			}
    			if (!stageData.hide_girlfriend && gfVersion != player2 && gfVersion != player1)
    			{
    				threadsMax++;
    				threadPool.run(() -> {
    					try { preloadCharacter(gfVersion); } catch (e:Dynamic) {}
    					completedThread();
    				});
    			}
    
    			if(threadsCompleted == threadsMax)
    			{
    				clearInvalids();
    				startThreads();
    				initialThreadCompleted = true;
    			}
    			return true;
    		}, isIntrusive))
    		.onError((err:Dynamic) -> {
    			trace('ERROR! while preparing song: $err');
    		});
    	}

    public function loadPreloadList():Dynamic {
        throw new haxe.Exception("TODO LoadingState.loadPreloadList");
    }

    public function loadCoolListFile():Dynamic {
        throw new haxe.Exception("TODO LoadingState.loadCoolListFile");
    }

    public function prepareToChartEditor():Dynamic {
        throw new haxe.Exception("TODO LoadingState.prepareToChartEditor");
    }

    public function _reset():Dynamic {
        throw new haxe.Exception("TODO LoadingState._reset");
    }

    public function _parsePreloadJson():Dynamic {
        throw new haxe.Exception("TODO LoadingState._parsePreloadJson");
    }

    public function _queueAssetByPrefix():Dynamic {
        throw new haxe.Exception("TODO LoadingState._queueAssetByPrefix");
    }

    public function _queueImage():Dynamic {
        throw new haxe.Exception("TODO LoadingState._queueImage");
    }

    public function _queueSound():Dynamic {
        throw new haxe.Exception("TODO LoadingState._queueSound");
    }

    public function _queueMusic():Dynamic {
        throw new haxe.Exception("TODO LoadingState._queueMusic");
    }

    public function _queueSong():Dynamic {
        throw new haxe.Exception("TODO LoadingState._queueSong");
    }

    public function _queueVideo():Dynamic {
        throw new haxe.Exception("TODO LoadingState._queueVideo");
    }

    public function _queueEvent():Dynamic {
        throw new haxe.Exception("TODO LoadingState._queueEvent");
    }

    public function _queueCharacter():Dynamic {
        throw new haxe.Exception("TODO LoadingState._queueCharacter");
    }

    public function _queueScriptsAndCharts():Dynamic {
        throw new haxe.Exception("TODO LoadingState._queueScriptsAndCharts");
    }

    public function _loadImage():Dynamic {
        throw new haxe.Exception("TODO LoadingState._loadImage");
    }

    public function _loadSound():Dynamic {
        throw new haxe.Exception("TODO LoadingState._loadSound");
    }

    public function _loadVideo():Dynamic {
        throw new haxe.Exception("TODO LoadingState._loadVideo");
    }

    public function _loadEvent():Dynamic {
        throw new haxe.Exception("TODO LoadingState._loadEvent");
    }

    public function _loadScriptContent():Dynamic {
        throw new haxe.Exception("TODO LoadingState._loadScriptContent");
    }

    public function isLuaBytecode():Dynamic {
        throw new haxe.Exception("TODO LoadingState.isLuaBytecode");
    }

    public function _ensureLuaBytecodeEmbedded():Dynamic {
        throw new haxe.Exception("TODO LoadingState._ensureLuaBytecodeEmbedded");
    }

    public function _closeBytecodeCompiler():Dynamic {
        throw new haxe.Exception("TODO LoadingState._closeBytecodeCompiler");
    }

    public function _runScriptsAndCharts():Dynamic {
        throw new haxe.Exception("TODO LoadingState._runScriptsAndCharts");
    }

    public function _loadFileByExt():Dynamic {
        throw new haxe.Exception("TODO LoadingState._loadFileByExt");
    }

    public function boot():Dynamic {
        throw new haxe.Exception("TODO LoadingState.boot");
    }

}
