package states.editors;

// 反编译移植：方法名与顺序来自官方 exe；方法体来自 /home/user/psych-1.0.4/source/states/editors/ChartingState.hx 的同名方法（逐字搬运，未做语义改写）。
// 命中 9 / 134，未命中 125（见文件尾 TODO）。

class EventEditorState {
    	public function new(?shouldReset:Bool = true)
    	{
    		this._shouldReset = shouldReset;
    		super();
    	}

    	override function create()
    	{
    		if(Difficulty.list.length < 1) Difficulty.resetList();
    		_keysPressedBuffer.resize(keysArray.length);
    
    		if(_shouldReset) Conductor.songPosition = 0;
    		persistentUpdate = false;
    		FlxG.mouse.visible = true;
    		FlxG.sound.list.add(vocals);
    		FlxG.sound.list.add(opponentVocals);
    
    		vocals.autoDestroy = false;
    		vocals.looped = true;
    		opponentVocals.autoDestroy = false;
    		opponentVocals.looped = true;
    
    		initPsychCamera();
    		camUI = new FlxCamera();
    		camUI.bgColor.alpha = 0;
    		FlxG.cameras.add(camUI, false);
    
    		chartEditorSave = new FlxSave();
    		chartEditorSave.bind('chart_editor_data', CoolUtil.getSavePath());
    
    		bg = new FlxSprite().loadGraphic(Paths.image('menuDesat'));
    		bg.antialiasing = ClientPrefs.data.antialiasing;
    		bg.scrollFactor.set();
    		add(bg);
    
    		if(chartEditorSave.data.autoSave != null) autoSaveCap = chartEditorSave.data.autoSave;
    		if(chartEditorSave.data.backupLimit != null) backupLimit = chartEditorSave.data.backupLimit;
    		if(chartEditorSave.data.vortex != null) vortexEnabled = chartEditorSave.data.vortex;
    
    		if(chartEditorSave.data.customBgColor == null) chartEditorSave.data.customBgColor = '303030';
    		if(chartEditorSave.data.customGridColors == null || chartEditorSave.data.customGridColors.length < 2)
    			chartEditorSave.data.customGridColors = ['DFDFDF', 'BFBFBF'];
    		if(chartEditorSave.data.customNextGridColors == null || chartEditorSave.data.customNextGridColors.length < 2)
    			chartEditorSave.data.customNextGridColors = ['5F5F5F', '4A4A4A'];
    		
    		changeTheme(chartEditorSave.data.theme != null ? chartEditorSave.data.theme : DEFAULT, false);
    
    		createGrids();
    
    		waveformSprite = new FlxSprite(gridBg.x + (SHOW_EVENT_COLUMN ? GRID_SIZE : 0), 0).makeGraphic(1, 1, 0x00FFFFFF);
    		waveformSprite.scrollFactor.x = 0;
    		waveformSprite.visible = false;
    		add(waveformSprite);
    
    		dummyArrow = new FlxSprite().makeGraphic(1, 1, FlxColor.WHITE);
    		dummyArrow.setGraphicSize(GRID_SIZE, GRID_SIZE);
    		dummyArrow.updateHitbox();
    		dummyArrow.scrollFactor.x = 0;
    		add(dummyArrow);
    
    		vortexIndicator = new FlxSprite(gridBg.x - GRID_SIZE, FlxG.height/2).loadGraphic(Paths.image('editors/vortex_indicator'));
    		vortexIndicator.setGraphicSize(GRID_SIZE);
    		vortexIndicator.updateHitbox();
    		vortexIndicator.scrollFactor.set();
    		vortexIndicator.active = false;
    		updateVortexColor();
    		add(vortexIndicator);
    		add(strumLineNotes);
    
    		add(behindRenderedNotes);
    		add(curRenderedNotes);
    		add(movingNotes);
    
    		eventLockOverlay = new FlxSprite(gridBg.x, 0).makeGraphic(1, 1, FlxColor.BLACK);
    		eventLockOverlay.alpha = 0.6;
    		eventLockOverlay.visible = false;
    		eventLockOverlay.scrollFactor.x = 0;
    		eventLockOverlay.scale.x = GRID_SIZE;
    		eventLockOverlay.updateHitbox();
    		add(eventLockOverlay);
    
    		timeLine = new FlxSprite(gridBg.x, 0).makeGraphic(1, 1, FlxColor.WHITE);
    		timeLine.setGraphicSize(Std.int(gridBg.width), 4);
    		timeLine.updateHitbox();
    		timeLine.screenCenter(Y);
    		timeLine.scrollFactor.set();
    		add(timeLine);
    		
    		var startX:Float = gridBg.x;
    		var startY:Float = FlxG.height/2;
    		vortexIndicator.visible = strumLineNotes.visible = strumLineNotes.active = vortexEnabled;
    		if(SHOW_EVENT_COLUMN) startX += GRID_SIZE;
    
    		for (i in 0...Std.int(GRID_PLAYERS * GRID_COLUMNS_PER_PLAYER))
    		{
    			var note:StrumNote = new StrumNote(startX + (GRID_SIZE * i), startY, i % GRID_COLUMNS_PER_PLAYER, 0);
    			note.scrollFactor.set();
    			note.playAnim('static');
    			note.alpha = 0.4;
    			note.updateHitbox();
    			if(note.width > note.height)
    				note.setGraphicSize(GRID_SIZE);
    			else
    				note.setGraphicSize(0, GRID_SIZE);
    	
    			note.updateHitbox();
    			note.x += GRID_SIZE/2 - note.width/2;
    			note.y += GRID_SIZE/2 - note.height/2;
    			strumLineNotes.add(note);
    		}
    
    		var columns:Int = 0;
    		var iconX:Float = gridBg.x;
    		var iconY:Float = 50;
    		if(SHOW_EVENT_COLUMN)
    		{
    			eventIcon = new FlxSprite(0, iconY).loadGraphic(Paths.image('editors/eventIcon'));
    			eventIcon.antialiasing = ClientPrefs.data.antialiasing;
    			eventIcon.alpha = 0.6;
    			eventIcon.setGraphicSize(30, 30);
    			eventIcon.updateHitbox();
    			eventIcon.scrollFactor.set();
    			add(eventIcon);
    			eventIcon.x = iconX + (GRID_SIZE * 0.5) - eventIcon.width/2;
    			iconX += GRID_SIZE;
    
    			columns++;
    		}
    
    		mustHitIndicator = FlxSpriteUtil.drawTriangle(new FlxSprite(0, iconY - 20).makeGraphic(16, 16, FlxColor.TRANSPARENT), 0, 0, 16);
    		mustHitIndicator.scrollFactor.set();
    		mustHitIndicator.flipY = true;
    		mustHitIndicator.offset.x += mustHitIndicator.width/2;
    		add(mustHitIndicator);
    
    		var gridStripes:Array<Int> = [];
    		for (i in 0...GRID_PLAYERS)
    		{
    			if(columns > 0) gridStripes.push(columns);
    			columns += GRID_COLUMNS_PER_PLAYER;
    
    			var icon:HealthIcon = new HealthIcon();
    			icon.autoAdjustOffset = false;
    			icon.y = iconY;
    			icon.alpha = 0.6;
    			icon.scrollFactor.set();
    			icon.scale.set(0.3, 0.3);
    			icon.updateHitbox();
    			icon.ID = i+1;
    			add(icon);
    			icons.push(icon);
    			
    			icon.x = iconX + GRID_SIZE * (GRID_COLUMNS_PER_PLAYER/2) - icon.width/2;
    			iconX += GRID_SIZE * GRID_COLUMNS_PER_PLAYER;
    		}
    		prevGridBg.stripes = nextGridBg.stripes = gridBg.stripes = gridStripes;
    		
    		selectionBox = new FlxSprite().makeGraphic(1, 1, FlxColor.CYAN);
    		selectionBox.alpha = 0.4;
    		selectionBox.blend = ADD;
    		selectionBox.scrollFactor.set();
    		selectionBox.visible = false;
    		add(selectionBox);
    
    		infoBox = new PsychUIBox(infoBoxPosition.x, infoBoxPosition.y, 220, 220, ['Information']);
    		infoBox.scrollFactor.set();
    		infoBox.cameras = [camUI];
    		infoText = new FlxText(15, 15, 230, '', 16);
    		infoText.scrollFactor.set();
    		infoBox.getTab('Information').menu.add(infoText);
    		add(infoBox);
    
    		mainBox = new PsychUIBox(mainBoxPosition.x, mainBoxPosition.y, 300, 280, ['Charting', 'Data', 'Events', 'Note', 'Section', 'Song']);
    		mainBox.selectedName = 'Song';
    		mainBox.scrollFactor.set();
    		mainBox.cameras = [camUI];
    		add(mainBox);
    
    		autoSaveIcon = new FlxSprite(50).loadGraphic(Paths.image('editors/autosave'));
    		autoSaveIcon.screenCenter(Y);
    		autoSaveIcon.scale.set(0.6, 0.6);
    		autoSaveIcon.antialiasing = ClientPrefs.data.antialiasing;
    		autoSaveIcon.scrollFactor.set();
    		autoSaveIcon.alpha = 0;
    		add(autoSaveIcon);
    
    		// save data positions for the UI boxes
    		if(chartEditorSave.data.mainBoxPosition != null && chartEditorSave.data.mainBoxPosition.length > 1)
    			mainBox.setPosition(chartEditorSave.data.mainBoxPosition[0], chartEditorSave.data.mainBoxPosition[1]);
    		if(chartEditorSave.data.infoBoxPosition != null && chartEditorSave.data.infoBoxPosition.length > 1)
    			infoBox.setPosition(chartEditorSave.data.infoBoxPosition[0], chartEditorSave.data.infoBoxPosition[1]);
    
    		upperBox = new PsychUIBox(40, 40, 330, 300, ['File', 'Edit', 'View']);
    		upperBox.scrollFactor.set();
    		upperBox.isMinimized = true;
    		upperBox.minimizeOnFocusLost = true;
    		upperBox.canMove = false;
    		upperBox.cameras = [camUI];
    		upperBox.bg.visible = false;
    		add(upperBox);
    
    		outputTxt = new FlxText(25, FlxG.height - 50, FlxG.width - 50, '', 20);
    		outputTxt.borderSize = 2;
    		outputTxt.borderStyle = OUTLINE_FAST;
    		outputTxt.scrollFactor.set();
    		outputTxt.cameras = [camUI];
    		outputTxt.alpha = 0;
    		add(outputTxt);
    
    		if(PlayState.SONG == null) //Atleast try to avoid crashes
    		{
    			openNewChart();
    		}
    
    		updateJsonData();
    		
    		// TABS
    		////// for main box
    		addChartingTab();
    		addDataTab();
    		addEventsTab();
    		addNoteTab();
    		addSectionTab();
    		addSongTab();
    		
    		////// for upper box
    		addFileTab();
    		addEditTab();
    		addViewTab();
    		//
    
    		loadMusic();
    		reloadNotesDropdowns();
    		if(!_shouldReset)
    		{
    			vocals.time = opponentVocals.time = FlxG.sound.music.time = Conductor.songPosition - Conductor.offset;
    			if(FlxG.sound.music.time >= vocals.length)
    				vocals.pause();
    			if(FlxG.sound.music.time >= opponentVocals.length)
    				opponentVocals.pause();
    		}
    
    		reloadNotes();
    		updateGridVisibility();
    
    		// CHARACTERS FOR THE DROP DOWNS
    		var gameOverCharacters:Array<String> = loadFileList('characters/', 'data/characterList.txt');
    		var characterList:Array<String> = gameOverCharacters.filter((name:String) -> (!name.endsWith('-dead') && !name.endsWith('-death')));
    		playerDropDown.list = characterList;
    		opponentDropDown.list = characterList;
    		girlfriendDropDown.list = characterList;
    
    		gameOverCharacters.insert(0, '');
    		gameOverCharacters.sort(function(a:String, b:String)
    		{
    			if((a == '' || a.endsWith('-dead') || a.endsWith('-death')) && !(b == '' || b.endsWith('-dead') || b.endsWith('-death'))) return -1; //Prioritize "-dead" or "-death" characters
    			return 0;
    		});
    		gameOverCharDropDown.list = gameOverCharacters;
    
    		stageDropDown.list = loadFileList('stages/', 'data/stageList.txt');
    		onChartLoaded();
    
    		var tipText:FlxText = new FlxText(FlxG.width - 210, FlxG.height - 30, 200, 'Press F1 for Help', 20);
    		tipText.cameras = [camUI];
    		tipText.setFormat(null, 16, FlxColor.WHITE, RIGHT);
    		tipText.borderColor = FlxColor.BLACK;
    		tipText.scrollFactor.set();
    		tipText.borderSize = 1;
    		tipText.active = false;
    		add(tipText);
    
    		tipBg = new FlxSprite().makeGraphic(1, 1, FlxColor.BLACK);
    		tipBg.cameras = [camUI];
    		tipBg.scale.set(FlxG.width, FlxG.height);
    		tipBg.updateHitbox();
    		tipBg.scrollFactor.set();
    		tipBg.visible = tipBg.active = false;
    		tipBg.alpha = 0.6;
    		add(tipBg);
    		
    		fullTipText = new FlxText(0, 0, FlxG.width - 200);
    		fullTipText.setFormat(Paths.font('vcr.ttf'), 24, FlxColor.WHITE, CENTER);
    		fullTipText.cameras = [camUI];
    		fullTipText.scrollFactor.set();
    		fullTipText.visible = fullTipText.active = false;
    		fullTipText.text = [
    			"W/S/Mouse Wheel - Move Conductor's Time",
    			"A/D - Change Sections",
    			"Q/E - Decrease/Increase Note Sustain Length",
    			"Hold Shift/Alt to Increase/Decrease move by 4x",
    			"",
    			"F12 - Preview Chart",
    			"Enter - Playtest Chart",
    			"Space - Stop/Resume song",
    			"",
    			"Alt + Click - Select Note(s)",
    			"Shift + Click - Select/Unselect Note(s)",
    			"Right Click - Selection Box",
    			"",
    			"R - Reset Section",
    			"Shift + R - Go Back to the Start of the Song",
    			"Z/X - Zoom in/out",
    			"Left/Right - Change Snap",
    			#if FLX_PITCH
    			"Left Bracket / Right Bracket - Change Song Playback Rate",
    			"ALT + Left Bracket / Right Bracket - Reset Song Playback Rate",
    			#end
    			"",
    			"Ctrl + Z - Undo",
    			"Ctrl + Y - Redo",
    			"Ctrl + X - Cut Selected Notes",
    			"Ctrl + C - Copy Selected Notes",
    			"Ctrl + V - Paste Copied Notes",
    			"Ctrl + A - Select all in current Section",
    			"Ctrl + S - Quicksave",
    		].join('\n');
    		fullTipText.screenCenter();
    		add(fullTipText);
    		super.create();
    	}

    	function loadFileList(mainFolder:String, ?optionalList:String = null, ?fileTypes:Array<String> = null)
    	{
    		if(fileTypes == null) fileTypes = ['.json'];
    
    		var fileList:Array<String> = [];
    		if(optionalList != null)
    		{
    			for (file in Mods.mergeAllTextsNamed(optionalList))
    			{
    				file = file.trim();
    				if(file.length > 0 && !fileList.contains(file))
    					fileList.push(file);
    			}
    		}
    
    		for (directory in Mods.directoriesWithFile(Paths.getSharedPath(), mainFolder))
    		{
    			for (file in FileSystem.readDirectory(directory))
    			{
    				var path = haxe.io.Path.join([directory, file.trim()]);
    				if (!FileSystem.isDirectory(path) && !file.startsWith('readme.'))
    				{
    					for (fileType in fileTypes)
    					{
    						var fileToCheck:String = file.substr(0, file.length - fileType.length);
    						if(fileToCheck.length > 0 && path.endsWith(fileType) && !fileList.contains(fileToCheck))
    						{
    							fileList.push(fileToCheck);
    							break;
    						}
    					}
    				}
    			}
    		}
    		return fileList;
    	}

    	function updateVortexColor()
    		vortexIndicator.color = quantColors[Std.int(FlxMath.bound(quantizations.indexOf(curQuant), 0, quantColors.length - 1))];
    
    	var sectionFirstNoteID:Int = 0;
    	var sectionFirstEventID:Int = 0;
    	var curSec:Int = 0;
    
    	var chartEditorSave:FlxSave;
    	var mainBox:PsychUIBox;
    	var mainBoxPosition:FlxPoint = FlxPoint.get(920, 40);
    	var infoBox:PsychUIBox;
    	var infoBoxPosition:FlxPoint = FlxPoint.get(1000, 360);
    	var upperBox:PsychUIBox;
    	
    	var camUI:FlxCamera;
    
    	var prevGridBg:ChartingGridSprite;
    	var gridBg:ChartingGridSprite;
    	var nextGridBg:ChartingGridSprite;
    	var waveformSprite:FlxSprite;
    	var scrollY:Float = 0;
    	
    	var zoomList:Array<Float> = [
    		0.25,
    		0.5,
    		1,
    		2,
    		3,
    		4,
    		6,
    		8,
    		12,
    		16,
    		24
    	];
    	var curZoom:Float = 1;
    
    	var mustHitIndicator:FlxSprite;
    	var eventIcon:FlxSprite;
    	var icons:Array<HealthIcon> = [];
    
    	var events:Array<EventMetaNote> = [];
    	var notes:Array<MetaNote> = [];
    
    	var behindRenderedNotes:FlxTypedGroup<MetaNote> = new FlxTypedGroup<MetaNote>();
    	var curRenderedNotes:FlxTypedGroup<MetaNote> = new FlxTypedGroup<MetaNote>();
    	var movingNotes:FlxTypedGroup<MetaNote> = new FlxTypedGroup<MetaNote>();
    	var eventLockOverlay:FlxSprite;
    	var vortexIndicator:FlxSprite;
    	var strumLineNotes:FlxTypedGroup<StrumNote> = new FlxTypedGroup<StrumNote>();
    	var dummyArrow:FlxSprite;
    	var isMovingNotes:Bool = false;
    	var movingNotesLastData:Int = 0;
    	var movingNotesLastY:Float = 0;
    	
    	var vocals:FlxSound = new FlxSound();
    	var opponentVocals:FlxSound = new FlxSound();
    
    	var timeLine:FlxSprite;
    	var infoText:FlxText;
    
    	var autoSaveIcon:FlxSprite;
    	var outputTxt:FlxText;
    
    	var selectionStart:FlxPoint = FlxPoint.get();
    	var selectionBox:FlxSprite;
    
    	var _shouldReset:Bool = true;
    	public function new(?shouldReset:Bool = true)
    	{
    		this._shouldReset = shouldReset;
    		super();
    	}

    	function updateSelectedEventText()
    	{
    		if(selectedNotes.length == 1 && selectedNotes[0].isEvent)
    		{
    			var eventNote:EventMetaNote = cast (selectedNotes[0], EventMetaNote);
    			curEventSelected = Std.int(FlxMath.bound(curEventSelected, 0, eventNote.events.length - 1));
    			selectedEventText.text = 'Selected Event: ${curEventSelected + 1} / ${eventNote.events.length}';
    			selectedEventText.visible = true;
    			
    			var myEvent:Array<String> = eventNote.events[curEventSelected];
    			if(myEvent != null)
    			{
    				var eventName:String = (myEvent[0] != null) ? myEvent[0] : '';
    				for (num => event in eventsList)
    				{
    					if(event[0] == eventName)
    					{
    						eventDropDown.selectedIndex = num;
    						break;
    					}
    				}
    				value1InputText.text = (myEvent[1] != null) ? myEvent[1] : '';
    				value2InputText.text = (myEvent[2] != null) ? myEvent[2] : '';
    			}
    		}
    		else selectedEventText.visible = false;
    	}

    	function undo()
    	{
    		if(isMovingNotes || currentUndo >= undoActions.length)
    		{
    			FlxG.sound.play(Paths.sound('cancelMenu'), 0.4);
    			return;
    		}
    
    		var action:UndoStruct = undoActions[currentUndo];
    		switch(action.action)
    		{
    			case ADD_NOTE:
    				actionRemoveNotes(action.data.notes, action.data.events);
    
    			case DELETE_NOTE:
    				actionPushNotes(action.data.notes, action.data.events);
    
    			case MOVE_NOTE:
    				actionRemoveNotes(action.data.movedNotes, action.data.movedEvents);
    				actionPushNotes(action.data.originalNotes, action.data.originalEvents);
    				onSelectNote();
    
    			case SELECT_NOTE:
    				resetSelectedNotes();
    				selectedNotes = action.data.old;
    				if(lockedEvents) selectedNotes = selectedNotes.filter((note:MetaNote) -> !note.isEvent);
    				onSelectNote();
    		}
    		showOutput('Undo #${currentUndo+1}: ${action.action}');
    		FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);
    		currentUndo++;
    	}

    	function redo()
    	{
    		if(isMovingNotes || currentUndo < 1)
    		{
    			FlxG.sound.play(Paths.sound('cancelMenu'), 0.4);
    			return;
    		}
    
    		currentUndo--;
    		var action:UndoStruct = undoActions[currentUndo];
    		switch(action.action)
    		{
    			case ADD_NOTE:
    				actionPushNotes(action.data.notes, action.data.events);
    
    			case DELETE_NOTE:
    				actionRemoveNotes(action.data.notes, action.data.events);
    
    			case MOVE_NOTE:
    				actionRemoveNotes(action.data.originalNotes, action.data.originalEvents);
    				actionPushNotes(action.data.movedNotes, action.data.movedEvents);
    				onSelectNote();
    
    			case SELECT_NOTE:
    				resetSelectedNotes();
    				selectedNotes = action.data.current;
    				if(lockedEvents) selectedNotes = selectedNotes.filter((note:MetaNote) -> !note.isEvent);
    				onSelectNote();
    		}
    		showOutput('Redo #${currentUndo+1}: ${action.action}');
    		FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);
    	}

    	override function update(elapsed:Float)
    	{
    		if(!fileDialog.completed)
    		{
    			lastFocus = PsychUIInputText.focusOn;
    			return;
    		}
    
    		for (num => key in keysArray)
    			_keysPressedBuffer[num] = FlxG.keys.checkStatus(key, JUST_PRESSED);
    
    		if(autoSaveCap > 0)
    		{
    			autoSaveTime += elapsed / 60.0;
    			//trace(autoSaveTime);
    			//#if debug if(FlxG.keys.justPressed.J) autoSaveTime += 20/60.0; #end
    			if(autoSaveTime >= autoSaveCap #if debug || FlxG.keys.justPressed.NUMPADMULTIPLY #end)
    			{
    				FlxTween.cancelTweensOf(autoSaveIcon);
    				autoSaveTime = 0;
    				autoSaveIcon.alpha = 0;
    				updateChartData();
    				var chartName:String = 'unknown';
    				if(Song.chartPath != null)
    				{
    					chartName = Song.chartPath.replace('\\', '/');
    					chartName = chartName.substring(chartName.lastIndexOf('/')+1, chartName.lastIndexOf('.'));
    				}
    				chartName += DateTools.format(Date.now(), '_%Y-%m-%d_%H-%M-%S');
    				var songCopy:SwagSong = Reflect.copy(PlayState.SONG);
    				Reflect.setField(songCopy, '__original_path', Song.chartPath);
    				var dataToSave:String = haxe.Json.stringify(songCopy);
    				//trace(chartName, dataToSave);
    				if(!FileSystem.isDirectory('backups')) FileSystem.createDirectory('backups');
    				File.saveContent('backups/$chartName.$BACKUP_EXT', dataToSave);
    
    				if(backupLimit > 0)
    				{
    					var files:Array<String> = FileSystem.readDirectory('backups/').filter((file:String) -> file.endsWith('.$BACKUP_EXT'));
    					if(files.length > backupLimit)
    					{
    						var incorrect:Array<String> = [];
    						var map:Map<String, Float> = [];
    						for(file in files)
    						{
    							var split:Array<String> = file.split('_');
    							if(split.length > 2) //is properly formatted
    							{
    								try
    								{
    									var timeStr:String = split[split.length-1].replace('-', ':');
    									timeStr = timeStr.substr(0, timeStr.indexOf('.'));
    
    									var fileJoin:String = split[split.length-2] + ' ' + timeStr;
    									var date:Date = Date.fromString(fileJoin);
    									//trace(fileJoin, date.getTime());
    									map.set(file, date.getTime());
    								}
    								catch(e:Exception)
    								{
    									incorrect.push(file);
    								}
    							}
    							else incorrect.push(file);
    						}
    
    						if(incorrect.length > 0) files = files.filter((file:String) -> !incorrect.contains(file));
    						files.sort(function(a:String, b:String) return map.get(a) > map.get(b) ? 1 : -1);
    
    						while(files.length > backupLimit)
    						{
    							var file = files.shift();
    							//trace('removed $file');
    							try
    							{
    								FileSystem.deleteFile('backups/$file');
    							}
    							catch(e:Exception) {}
    						}
    					}
    				}
    
    				FlxTween.tween(autoSaveIcon, {alpha: 1}, 0.5, {onComplete: function(_)
    					FlxTween.tween(autoSaveIcon, {alpha: 0}, 0.5, {startDelay: 2})
    				});
    			}
    		}
    
    		ClientPrefs.toggleVolumeKeys(PsychUIInputText.focusOn == null);
    
    		var lastTime:Float = Conductor.songPosition;
    		outputAlpha = Math.max(0, outputAlpha - elapsed);
    		var holdingAlt:Bool = FlxG.keys.pressed.ALT;
    		if(FlxG.sound.music != null)
    		{
    			if(PsychUIInputText.focusOn == null) //If not typing anything
    			{
    				if(FlxG.keys.justPressed.F12)
    				{
    					super.update(elapsed);
    					openEditorPlayState();
    					lastFocus = PsychUIInputText.focusOn;
    					return;
    				}
    				else if(FlxG.keys.justPressed.F1)
    				{
    					var vis:Bool = !fullTipText.visible;
    					tipBg.visible = tipBg.active = fullTipText.visible = fullTipText.active = vis;
    				}
    
    				var goingBack:Bool = false;
    				if(FlxG.keys.pressed.RBRACKET || (FlxG.keys.pressed.LBRACKET && (goingBack = true)))
    				{
    					if(holdingAlt)
    					{
    						if(playbackRate != 1)
    						{
    							playbackRate = 1;
    							setPitch();
    						}
    					}
    					else
    					{
    						playbackRate = FlxMath.bound(playbackRate + elapsed * (!goingBack ? 1 : -1), playbackSlider.min, playbackSlider.max);
    						setPitch();
    					}
    					playbackSlider.value = playbackRate;
    				}
    
    				if(vortexEnabled && _keysPressedBuffer.contains(true))
    				{
    					var typeSelected:String = noteTypes[noteTypeDropDown.selectedIndex];
    					if(typeSelected != null)
    					{
    						typeSelected = typeSelected.trim();
    						if(typeSelected.length < 1) typeSelected = null;
    					}
    
    					var sectionStart:Float = cachedSectionTimes[curSec];
    					var strumTime:Float = Conductor.songPosition - sectionStart;
    					strumTime -= strumTime % (Conductor.stepCrochet * 16 / curQuant);
    					strumTime += sectionStart;
    
    					trace('Vortex editor press at time: $strumTime');
    					var deletedNotes:Array<MetaNote> = [];
    					var addedNotes:Array<MetaNote> = [];
    					for (num => press in _keysPressedBuffer)
    					{
    						if(!press) continue;
    
    						// Try to find a note to delete first
    						var didDelete:Bool = false;
    						for (note in curRenderedNotes)
    						{
    							if(note == null || note.isEvent) continue;
    
    							if(note.songData[1] == num && Math.abs(strumTime - note.strumTime) < 1)
    							{
    								deletedNotes.push(note);
    								didDelete = true;
    								break;
    							}
    						}
    
    						if(didDelete) continue;
    
    						// If no notes were found, add a new in its place
    						var didAdd:Bool = false;
    						var noteSetupData:Array<Dynamic> = [strumTime, num, 0];
    						if(typeSelected != null) noteSetupData.push(typeSelected);
    	
    						var noteAdded:MetaNote = createNote(noteSetupData);
    						for (num in sectionFirstNoteID...notes.length)
    						{
    							var note = notes[num];
    							if(note.strumTime >= strumTime)
    							{
    								notes.insert(num, noteAdded);
    								didAdd = true;
    								break;
    							}
    						}
    						if(!didAdd) notes.push(noteAdded);
    						addedNotes.push(noteAdded);
    					}
    
    					if(deletedNotes.length > 0)
    					{
    						var wasSelected:Bool = false;
    						for (note in deletedNotes)
    						{
    							if(selectedNotes.contains(note))
    							{
    								selectedNotes.remove(note);
    								wasSelected = true;
    							}
    							notes.remove(note);
    						}
    						if(wasSelected) onSelectNote();
    						addUndoAction(DELETE_NOTE, {notes: deletedNotes});
    					}
    					if(addedNotes.length > 0)
    						addUndoAction(ADD_NOTE, {notes: addedNotes});
    
    					softReloadNotes(true);
    				}
    				else if(FlxG.keys.justPressed.A != FlxG.keys.justPressed.D && !holdingAlt)
    				{
    					if(FlxG.sound.music.playing)
    						setSongPlaying(false);
    
    					var shiftAdd:Int = FlxG.keys.pressed.SHIFT ? 4 : 1;
    
    					if(FlxG.keys.justPressed.A)
    					{
    						if(curSec - shiftAdd < 0) shiftAdd = curSec;
    
    						if(shiftAdd > 0)
    						{
    							loadSection(curSec - shiftAdd);
    							Conductor.songPosition = FlxG.sound.music.time = cachedSectionTimes[curSec] - Conductor.offset + 0.000001;
    						}
    					}
    					else if(FlxG.keys.justPressed.D)
    					{
    						if(curSec + shiftAdd >= PlayState.SONG.notes.length) shiftAdd = PlayState.SONG.notes.length - curSec - 1;
    						
    						if(shiftAdd > 0)
    						{
    							loadSection(curSec + shiftAdd);
    							Conductor.songPosition = FlxG.sound.music.time = cachedSectionTimes[curSec] - Conductor.offset + 0.000001;
    						}
    					}
    				}
    				else if(FlxG.keys.justPressed.HOME)
    				{
    					setSongPlaying(false);
    					Conductor.songPosition = FlxG.sound.music.time = 0;
    					loadSection(0);
    				}
    				else if(FlxG.keys.justPressed.END)
    				{
    					setSongPlaying(false);
    					Conductor.songPosition = FlxG.sound.music.time = FlxG.sound.music.length - 1;
    					loadSection(PlayState.SONG.notes.length - 1);
    				}
    				else if(FlxG.keys.justPressed.R)
    				{
    					var timeToGoBack:Float = 0;
    					if(!FlxG.keys.pressed.SHIFT) timeToGoBack = cachedSectionTimes[curSec] + (curSec > 0 ? 0.000001 : 0);
    					else loadSection(0);
    					Conductor.songPosition = FlxG.sound.music.time = vocals.time = opponentVocals.time = timeToGoBack;
    				}
    				else if(FlxG.keys.pressed.W != FlxG.keys.pressed.S || FlxG.mouse.wheel != 0)
    				{
    					if(FlxG.sound.music.playing)
    						setSongPlaying(false);
    
    					if(mouseSnapCheckBox.checked && FlxG.mouse.wheel != 0)
    					{
    						var snap:Float = Conductor.stepCrochet / (curQuant/16) / curZoom;
    						var timeAdd:Float = (FlxG.keys.pressed.SHIFT ? 4 : 1) / (holdingAlt ? 4 : 1) * -FlxG.mouse.wheel * snap;
    						var time:Float = Math.round((FlxG.sound.music.time + timeAdd) / snap) * snap;
    						if(time > 0) time += 0.000001; //goes at the start of a section more properly
    						FlxG.sound.music.time = time;
    					}
    					else
    					{
    						var speedMult:Float = (FlxG.keys.pressed.SHIFT ? 4 : 1) * (FlxG.mouse.wheel != 0 ? 4 : 1) / (holdingAlt ? 4 : 1);
    						if(FlxG.keys.pressed.W || FlxG.mouse.wheel > 0)
    							FlxG.sound.music.time -= Conductor.crochet * speedMult * 1.5 * elapsed / curZoom;
    						else if(FlxG.keys.pressed.S || FlxG.mouse.wheel < 0)
    							FlxG.sound.music.time += Conductor.crochet * speedMult * 1.5 * elapsed / curZoom;
    					}
    
    					FlxG.sound.music.time = FlxMath.bound(FlxG.sound.music.time, 0, FlxG.sound.music.length - 1);
    					if(FlxG.sound.music.playing) setSongPlaying(!FlxG.sound.music.playing);
    				}
    				else if(FlxG.keys.justPressed.SPACE)
    				{
    					setSongPlaying(!FlxG.sound.music.playing);
    				}
    			}
    
    			if(!songFinished) Conductor.songPosition = FlxMath.bound(FlxG.sound.music.time + Conductor.offset, 0, FlxG.sound.music.length - 1);
    			updateScrollY();
    		}
    
    		super.update(elapsed);
    		
    		if(songFinished)
    		{
    			onSongComplete();
    			lastTime = FlxG.sound.music.time;
    			songFinished = false;
    		}
    		else if(FlxG.sound.music != null)
    		{
    			if(FlxG.sound.music.time >= vocals.length)
    				vocals.pause();
    			if(FlxG.sound.music.time >= opponentVocals.length)
    				opponentVocals.pause();
    
    			while(curSec > 0 && Conductor.songPosition < cachedSectionTimes[curSec])
    				loadSection(curSec - 1);
    			while(curSec < cachedSectionTimes.length - 1 && Conductor.songPosition >= cachedSectionTimes[curSec + 1])
    				loadSection(curSec + 1);
    		}
    
    		if(PsychUIInputText.focusOn == null && lastFocus == null)
    		{
    			var doCut:Bool = false;
    			var canContinue:Bool = true;
    			if(FlxG.keys.justPressed.ENTER)
    			{
    				goToPlayState();
    				return;
    			}
    			else if(FlxG.keys.pressed.CONTROL && !isMovingNotes && (FlxG.keys.justPressed.Z || FlxG.keys.justPressed.Y || FlxG.keys.justPressed.X ||
    				FlxG.keys.justPressed.C || FlxG.keys.justPressed.V || FlxG.keys.justPressed.A || FlxG.keys.justPressed.S))
    			{
    				canContinue = false;
    				if(FlxG.keys.justPressed.Z)
    					undo();
    				else if(FlxG.keys.justPressed.Y)
    					redo();
    				else if((doCut = FlxG.keys.justPressed.X) || FlxG.keys.justPressed.C) // Cut (Ctrl + X) and Copy (Ctrl + C)
    				{
    					if(selectedNotes.length > 0)
    					{
    						copiedNotes = [];
    						copiedEvents = [];
    						var pushedNotes:Array<Array<Dynamic>> = [];
    
    						for (note in selectedNotes)
    						{
    							if(note == null) continue;
    
    							var copied:Array<Dynamic> = makeNoteDataCopy(note.songData, note.isEvent);
    							pushedNotes.push(copied);
    							if(note.isEvent) copiedEvents.push(copied);
    							else copiedNotes.push(copied);
    						}
    						pushedNotes.sort((a:Array<Dynamic>, b:Array<Dynamic>) -> FlxSort.byValues(FlxSort.ASCENDING, a[0], b[0]));
    						
    						var minTime:Float = pushedNotes[0][0];
    						for (note in pushedNotes)
    							note[0] -= minTime;
    					}
    				}
    				else if(FlxG.keys.justPressed.V) // Paste (Ctrl + V)
    				{
    					if(copiedNotes.length > 0 || copiedEvents.length > 0)
    					{
    						selectionBox.visible = false;
    						stopMovingNotes();
    						resetSelectedNotes();
    						selectedNotes = pasteCopiedNotesToSection();
    						selectedNotes.sort(PlayState.sortByTime);
    
    						var didFind:Bool = false;
    						var minNoteData:Float = Math.POSITIVE_INFINITY;
    						for (note in selectedNotes)
    						{
    							if(note == null || note.isEvent) continue;
    
    							if(minNoteData > note.songData[1]) minNoteData = note.songData[1];
    							didFind = true;
    						}
    						if(!didFind) minNoteData = 0;
    						
    						var pushedNotes:Array<MetaNote> = [];
    						var pushedEvents:Array<EventMetaNote> = [];
    						for (note in selectedNotes)
    						{
    							if(note == null) continue;
    
    							if(!note.isEvent)
    							{
    								note.changeNoteData(Std.int(note.songData[1] - minNoteData));
    								pushedNotes.push(note);
    							}
    							else pushedEvents.push(cast (note, EventMetaNote));
    						}
    						addUndoAction(ADD_NOTE, {notes: pushedNotes, events: pushedEvents});
    						moveSelectedNotes(Std.int(minNoteData), selectedNotes[0].y);
    					}
    				}
    				else if(FlxG.keys.justPressed.A) // Select All (Ctrl + A)
    				{
    					var sel = selectedNotes;
    					selectedNotes = curRenderedNotes.members.copy();
    					addUndoAction(SELECT_NOTE, {old: sel, current: selectedNotes.copy()});
    					onSelectNote();
    					trace('Notes selected: ' + selectedNotes.length);
    				}
    				else if(FlxG.keys.justPressed.S) // Save (Ctrl + S)
    					saveChart();
    			}
    			
    			if(doCut || FlxG.keys.justPressed.DELETE || FlxG.keys.justPressed.BACKSPACE || (isMovingNotes && (FlxG.mouse.justPressedRight || FlxG.keys.justPressed.ESCAPE))) // Delete button
    			{
    				if(selectedNotes.length > 0)
    				{
    					var removedNotes:Array<MetaNote> = [];
    					var removedEvents:Array<EventMetaNote> = [];
    					while(selectedNotes.length > 0)
    					{
    						var note:MetaNote = selectedNotes[0];
    						selectedNotes.shift();
    						if(note == null) continue;
    		
    						var kind:String = !note.isEvent ? 'note' : 'event';
    						trace('Removed $kind at time: ${note.strumTime}');
    						if(!note.isEvent)
    						{
    							notes.remove(note);
    							removedNotes.push(note);
    						}
    						else
    						{
    							var ev:EventMetaNote = cast (note, EventMetaNote);
    							events.remove(ev);
    							removedEvents.push(ev);
    						}
    					}
    					movingNotes.clear();
    					isMovingNotes = false;
    					selectedNotes = [];
    					onSelectNote();
    					softReloadNotes();
    					addUndoAction(DELETE_NOTE, {notes: removedNotes, events: removedEvents});
    				}
    			}
    			else if(canContinue)
    			{
    				if(FlxG.keys.justPressed.LEFT != FlxG.keys.justPressed.RIGHT) //Lower/Higher quant
    				{
    					if(FlxG.keys.justPressed.LEFT)
    						curQuant = quantizations[Std.int(Math.max(quantizations.indexOf(curQuant) - 1, 0))];
    					else
    						curQuant = quantizations[Std.int(Math.min(quantizations.indexOf(curQuant) + 1, quantizations.length - 1))];
    					forceDataUpdate = true;
    				}
    				else if(FlxG.keys.justPressed.Z != FlxG.keys.justPressed.X) //Decrease/Increase Zoom
    				{
    					if(FlxG.keys.justPressed.Z)
    						curZoom = zoomList[Std.int(Math.max(zoomList.indexOf(curZoom) - 1, 0))];
    					else
    						curZoom = zoomList[Std.int(Math.min(zoomList.indexOf(curZoom) + 1, zoomList.length - 1))];
    	
    					notes.sort(PlayState.sortByTime);
    					var noteSec:Int = 0;
    					var nextSectionTime:Float = cachedSectionTimes[noteSec + 1];
    					var curSectionTime:Float = cachedSectionTimes[noteSec];
    					for (num => note in notes)
    					{
    						if(note == null) continue;
    			
    						while(cachedSectionTimes[noteSec + 1] <= note.strumTime)
    						{
    							noteSec++;
    							nextSectionTime = cachedSectionTimes[noteSec + 1];
    							curSectionTime = cachedSectionTimes[noteSec];
    						}
    						positionNoteYOnTime(note, noteSec);
    						note.updateSustainToZoom(cachedSectionCrochets[noteSec] / 4, curZoom);
    					}
    	
    					for (event in events)
    					{
    						var secNum:Int = 0;
    						for (time in cachedSectionTimes)
    						{
    							if(time > event.strumTime) break;
    							secNum++;
    						}
    						positionNoteYOnTime(event, secNum);
    					}
    					loadSection();
    					showOutput('Zoom: ${Math.round(curZoom * 100)}%');
    					updateScrollY();
    				}
    			}
    		}
    
    		if(selectionBox.visible)
    		{
    			if(FlxG.mouse.releasedRight)
    			{
    				var sel = selectedNotes.copy();
    				updateSelectionBox();
    				if(!FlxG.keys.pressed.SHIFT && !holdingAlt)
    					resetSelectedNotes();
    
    				var selectionBounds = selectionBox.getScreenBounds(null, camUI);
    				for (note in curRenderedNotes)
    				{
    					if(note == null) continue;
    
    					if(!selectedNotes.contains(note) || holdingAlt /*&& FlxG.overlap(selectionBox, note)*/) //overlap doesnt work here
    					{
    						var noteBounds = note.getScreenBounds(null, camUI);
    						noteBounds.top -= scrollY;
    						noteBounds.bottom -= scrollY;
    
    						if(selectionBounds.overlaps(noteBounds))
    						{
    							if(holdingAlt && selectedNotes.contains(note))
    							{
    								selectedNotes.remove(note);
    								note.colorTransform.redMultiplier = note.colorTransform.greenMultiplier = note.colorTransform.blueMultiplier = 1;
    								if(note.animation.curAnim != null) note.animation.curAnim.curFrame = 0;
    							}
    							else selectedNotes.push(note);
    							onSelectNote();
    						}
    					}
    				}
    				selectionBox.visible = false;
    				addUndoAction(SELECT_NOTE, {old: sel, current: selectedNotes.copy()});
    			}
    			else if(FlxG.mouse.justMoved)
    				updateSelectionBox();
    		}
    		else if(FlxG.mouse.pressedRight && (FlxG.mouse.deltaScreenX != 0 || FlxG.mouse.deltaScreenY != 0))
    		{
    			selectionBox.setPosition(FlxG.mouse.screenX, FlxG.mouse.screenY);
    			selectionStart.set(FlxG.mouse.screenX, FlxG.mouse.screenY);
    			selectionBox.visible = true;
    			updateSelectionBox();
    		}
    		
    		if(FlxG.mouse.justPressed && (FlxG.mouse.overlaps(mainBox.bg) || FlxG.mouse.overlaps(infoBox.bg)))
    			ignoreClickForThisFrame = true;
    
    		var minX:Float = gridBg.x;
    		if(SHOW_EVENT_COLUMN && lockedEvents) minX += GRID_SIZE;
    
    		if(isMovingNotes && FlxG.mouse.justReleased)
    			stopMovingNotes();
    
    		if(FlxG.mouse.x >= minX && FlxG.mouse.x < gridBg.x + gridBg.width)
    		{
    			var diffX:Float = FlxG.mouse.x - gridBg.x;
    			var diffY:Float = FlxG.mouse.y - gridBg.y;
    			if(!FlxG.keys.pressed.SHIFT)
    				diffY -= diffY % (GRID_SIZE / (curQuant/16));
    
    			if(nextGridBg.visible) diffY = Math.min(diffY, gridBg.height + nextGridBg.height);
    			else diffY = Math.min(diffY, gridBg.height);
    
    			if(prevGridBg.visible) diffY = Math.max(diffY, -prevGridBg.height);
    			else diffY = Math.max(diffY, 0);
    
    			var noteData:Int = Math.floor(diffX / GRID_SIZE);
    			dummyArrow.visible = !selectionBox.visible;
    			dummyArrow.x = gridBg.x + noteData * GRID_SIZE;
    			if(SHOW_EVENT_COLUMN)
    				noteData--;
    
    			if(FlxG.keys.pressed.SHIFT || FlxG.mouse.y >= gridBg.y || !prevGridBg.visible)
    				dummyArrow.y = gridBg.y + diffY;
    			else
    			{
    				var t:Float = (diffY - (GRID_SIZE / (curQuant/16)));
    				if(FlxG.mouse.y >= gridBg.y) t *= curZoom;
    				dummyArrow.y = gridBg.y + t;
    			}
    
    			if(isMovingNotes)
    			{
    				// Move note data
    				var nData:Int = Std.int(Math.max(0, noteData));
    				if(movingNotesLastData != nData)
    				{
    					var isFirst:Bool = true;
    					var movingNotesMinData:Int = 0;
    					var movingNotesMaxData:Int = 0;
    					for (note in selectedNotes) //Find boundaries first
    					{
    						if(note == null || note.isEvent) continue;
    	
    						var data:Int = note.songData[1];
    						if(isFirst || data < movingNotesMinData) movingNotesMinData = data;
    						if(data > movingNotesMaxData) movingNotesMaxData = data;
    						isFirst = false;
    					}
    
    					var diff:Int = nData - movingNotesLastData;
    					var maxn:Int = (GRID_PLAYERS * GRID_COLUMNS_PER_PLAYER) - 1;
    					movingNotesMinData += diff;
    					movingNotesMaxData += diff;
    					if(movingNotesMinData < 0)
    						diff -= movingNotesMinData;
    					else if(movingNotesMaxData > maxn)
    						diff -= movingNotesMaxData - maxn;
    
    					for (note in movingNotes)
    					{
    						if(note == null || note.isEvent) continue; //Events shouldn't change note data as they don't have one
    
    						note.changeNoteData(note.songData[1] + diff);
    						positionNoteXByData(note);
    					}
    				}
    				movingNotesLastData = nData;
    
    				// Move note strum time
    				if(dummyArrow.y != movingNotesLastY)
    				{
    					var diff:Float = dummyArrow.y - movingNotesLastY;
    					var curSecRow:Int = 0;
    					for (note in movingNotes) //Try to figure out new strum time for the notes, DEFINITELY INACCURATE WITH BPM CHANGING, ALTHOUGH UNTESTED
    					{
    						if(note == null) continue;
    
    						note.chartY += diff;
    						var row:Float = (note.chartY / GRID_SIZE) * curZoom;
    						while(curSecRow + 1 < cachedSectionRow.length && cachedSectionRow[curSecRow] <= row)
    						{
    							curSecRow++;
    						}
    
    						note.setStrumTime(Math.max(-5000, note.strumTime + (diff * cachedSectionCrochets[curSecRow] / 4) / GRID_SIZE * curZoom));
    						positionNoteYOnTime(note, curSecRow);
    						if(note.isEvent) cast (note, EventMetaNote).updateEventText();
    					}
    					movingNotesLastY = dummyArrow.y;
    				}
    			}
    			else if(FlxG.mouse.justPressed && !ignoreClickForThisFrame)
    			{
    				if(FlxG.keys.pressed.CONTROL && FlxG.mouse.justPressed)
    				{
    					if(selectedNotes.length > 0)
    						moveSelectedNotes(noteData, dummyArrow.y);
    					else
    						showOutput('You must select notes to move them!', true);
    				}
    				else if(FlxG.mouse.x >= gridBg.x && FlxG.mouse.x < gridBg.x + gridBg.width)
    				{
    					var closeNotes:Array<MetaNote> = curRenderedNotes.members.filter(function(note:MetaNote)
    					{
    						var chartY:Float = FlxG.mouse.y - note.chartY;
    						return ((note.isEvent && noteData < 0) || (!note.isEvent && note.songData[1] == noteData)) && chartY >= 0 && chartY < GRID_SIZE;
    					});
    					closeNotes.sort(function(a:MetaNote, b:MetaNote) return Math.abs(a.strumTime - FlxG.mouse.y) < Math.abs(b.strumTime - FlxG.mouse.y) ? 1 : -1);
    
    					var closest = closeNotes[0];
    					if(closest != null && (!closest.isEvent || !lockedEvents))
    					{
    						if(FlxG.keys.pressed.SHIFT || holdingAlt) // Select Note/Event
    						{
    							var sel = selectedNotes.copy();
    							if(!selectedNotes.contains(closest))
    							{
    								selectedNotes.push(closest);
    								addUndoAction(SELECT_NOTE, {old: sel, current: selectedNotes.copy()});
    							}
    							else if(!holdingAlt)
    							{
    								resetSelectedNotes();
    								selectedNotes.remove(closest);
    								addUndoAction(SELECT_NOTE, {old: sel, current: selectedNotes.copy()});
    							}
    							trace('Notes selected: ' + selectedNotes.length);
    						}
    						else if(!FlxG.keys.pressed.CONTROL) // Remove Note/Event
    						{
    							var kind:String = !closest.isEvent ? 'note' : 'event';
    							trace('Removed $kind at time: ${closest.strumTime}');
    							if(!closest.isEvent)
    								notes.remove(closest);
    							else
    								events.remove(cast (closest, EventMetaNote));
    
    							selectedNotes.remove(closest);
    							curRenderedNotes.remove(closest, true);
    							addUndoAction(DELETE_NOTE, !closest.isEvent ? {notes: [closest]} : {events: [closest]});
    						}
    						if(selectedNotes.length == 1) onSelectNote();
    						forceDataUpdate = true;
    					}
    					else if(!holdingAlt && FlxG.mouse.y >= gridBg.y && FlxG.mouse.y < gridBg.y + gridBg.height) // Add note
    					{
    						var strumTime:Float = (diffY / GRID_SIZE * Conductor.stepCrochet / curZoom) + cachedSectionTimes[curSec];
    						if(noteData >= 0)
    						{
    							trace('Added note at time: $strumTime');
    							var didAdd:Bool = false;
    
    							var noteSetupData:Array<Dynamic> = [strumTime, noteData, 0];
    							var typeSelected:String = noteTypes[noteTypeDropDown.selectedIndex].trim();
    							if(typeSelected != null && typeSelected.length > 0)
    								noteSetupData.push(typeSelected);
    
    							var noteAdded:MetaNote = createNote(noteSetupData);
    							for (num in sectionFirstNoteID...notes.length)
    							{
    								var note = notes[num];
    								if(note.strumTime >= strumTime)
    								{
    									notes.insert(num, noteAdded);
    									didAdd = true;
    									break;
    								}
    							}
    							if(!didAdd) notes.push(noteAdded);
    
    							if(!holdingAlt)
    								resetSelectedNotes();
    
    							selectedNotes.push(noteAdded);
    							addUndoAction(ADD_NOTE, {notes: [noteAdded]});
    						}
    						else if(!lockedEvents)
    						{
    							trace('Added event at time: $strumTime');
    							var didAdd:Bool = false;
    
    							var eventAdded:EventMetaNote = createEvent([strumTime, [[eventsList[Std.int(Math.max(eventDropDown.selectedIndex, 0))][0], value1InputText.text, value2InputText.text]]]);
    							for (num in sectionFirstEventID...events.length)
    							{
    								var event = events[num];
    								if(event.strumTime >= strumTime)
    								{
    									events.insert(num, eventAdded);
    									didAdd = true;
    									break;
    								}
    							}
    							if(!didAdd) events.push(eventAdded);
    
    							if(!holdingAlt)
    								resetSelectedNotes();
    
    							selectedNotes.push(eventAdded);
    							addUndoAction(ADD_NOTE, {events: [eventAdded]});
    						}
    						onSelectNote();
    						softReloadNotes();
    					}
    				}
    			}
    		}
    		else if(!ignoreClickForThisFrame)
    		{
    			if(FlxG.mouse.justPressed)
    				resetSelectedNotes();
    
    			dummyArrow.visible = false;
    		}
    		ignoreClickForThisFrame = false;
    
    		if(Conductor.songPosition != lastTime || forceDataUpdate)
    		{
    			var curTime:String = FlxStringUtil.formatTime(Conductor.songPosition / 1000, true);
    			var songLength:String = (FlxG.sound.music != null) ? FlxStringUtil.formatTime(FlxG.sound.music.length / 1000, true) : '???';
    			var str:String =  '$curTime / $songLength' +
    							  '\n\nSection: $curSec' +
    							  '\nBeat: $curBeat' +
    							  '\nStep: $curStep' +
    							  '\n\nBeat Snap: ${curQuant} / 16' +
    							  '\nSelected: ${selectedNotes.length}';
    
    			if(str != infoText.text)
    			{
    				infoText.text = str;
    				if(infoText.autoSize) infoText.autoSize = false;
    			}
    
    			var vortexPlaying:Bool = (vortexEnabled && FlxG.sound.music != null && FlxG.sound.music.playing);
    			var canPlayHitSound:Bool = (FlxG.sound.music != null && FlxG.sound.music.playing && lastTime < Conductor.songPosition);
    			var hitSoundPlayer:Bool = (hitsoundPlayerStepper.value > 0);
    			var hitSoundOpp:Bool = (hitsoundOpponentStepper.value > 0);
    			for (note in curRenderedNotes)
    			{
    				if(note == null || note.isEvent) continue;
    
    				note.alpha = (note.strumTime >= Conductor.songPosition) ? 1 : 0.6;
    				if(Conductor.songPosition > note.strumTime && lastTime <= note.strumTime)
    				{
    					if(canPlayHitSound)
    					{
    						if(hitSoundPlayer && note.mustPress)
    						{
    							FlxG.sound.play(Paths.sound('hitsound'), hitsoundPlayerStepper.value);
    							hitSoundPlayer = false;
    						}
    						else if(hitSoundOpp && !note.mustPress)
    						{
    							FlxG.sound.play(Paths.sound('hitsound'), hitsoundOpponentStepper.value);
    							hitSoundOpp = false;
    						}
    					}
    
    					if(vortexPlaying)
    					{
    						var strumNote:StrumNote = strumLineNotes.members[note.songData[1]];
    						if(strumNote != null)
    						{
    							strumNote.playAnim('confirm', true);
    							strumNote.resetAnim = Math.max(Conductor.stepCrochet * 1.25, note.sustainLength) / 1000 / playbackRate;
    						}
    					}
    				}
    			}
    			forceDataUpdate = false;
    			
    			// moved from beatHit()
    			if(metronomeStepper.value > 0 && lastBeatHit != curBeat)
    				FlxG.sound.play(Paths.sound('Metronome_Tick'), metronomeStepper.value);
    
    			lastBeatHit = curBeat;
    		}
    
    		if(selectedNotes.length > 0)
    		{
    			noteSelectionSine += elapsed;
    			var sineValue:Float = 0.75 + Math.cos(Math.PI * noteSelectionSine * (isMovingNotes ? 8 : 2)) / 4;
    			//trace(sineValue);
    
    			var qPress = FlxG.keys.justPressed.Q;
    			var ePress = FlxG.keys.justPressed.E;
    			var addSus = (FlxG.keys.pressed.SHIFT ? 4 : 1) * (Conductor.stepCrochet / 2);
    			if(qPress) addSus *= -1;
    
    			if(qPress != ePress && selectedNotes.length != 1)
    				susLengthStepper.value += addSus;
    
    			var noteSec:Int = 0;
    			for (note in selectedNotes)
    			{
    				if(note == null || !note.exists) continue;
    
    				if(!note.isEvent)
    				{
    					if(qPress != ePress)
    					{
    						while(cachedSectionTimes.length > noteSec + 1 && cachedSectionTimes[noteSec + 1] <= note.strumTime)
    							noteSec++;
    
    						note.setSustainLength(note.sustainLength + addSus, cachedSectionCrochets[noteSec] / 4, curZoom);
    						if(selectedNotes.length == 1)
    							susLengthStepper.value = note.sustainLength;
    					}
    					note.animation.update(elapsed); //let selected notes be animated for better visibility
    				}
    				note.colorTransform.redMultiplier = note.colorTransform.greenMultiplier = note.colorTransform.blueMultiplier = sineValue;
    			}
    		}
    		else noteSelectionSine = 0;
    
    		outputTxt.alpha = outputAlpha;
    		outputTxt.visible = (outputAlpha > 0);
    		FlxG.camera.scroll.y = scrollY;
    		lastFocus = PsychUIInputText.focusOn;
    	}

    	override function destroy()
    	{
    		Note.globalRgbShaders = [];
    		backend.NoteTypesConfig.clearNoteTypesData();
    
    		for (num => text in MetaNote.noteTypeTexts)
    			text.destroy();
    
    		MetaNote.noteTypeTexts = [];
    		fileDialog.destroy();
    		super.destroy();
    	}

    public function syncConductorTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.syncConductorTime");
    }

    public function getBpmAtTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getBpmAtTime");
    }

    public function applyConductorBPM():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.applyConductorBPM");
    }

    public function updateLoadingMessage():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.updateLoadingMessage");
    }

    public function removeLoadingOverlay():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.removeLoadingOverlay");
    }

    public function runDeferredInit():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.runDeferredInit");
    }

    public function getSongPath():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getSongPath");
    }

    public function clearSongAudioCache():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.clearSongAudioCache");
    }

    public function autoLoadEvents():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.autoLoadEvents");
    }

    public function askZeroEventBehavior():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.askZeroEventBehavior");
    }

    public function setPreviewPaused():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.setPreviewPaused");
    }

    public function refreshFadeOverlayVisibility():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.refreshFadeOverlayVisibility");
    }

    public function stopScreenShake():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.stopScreenShake");
    }

    public function getPreviewTimeMs():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getPreviewTimeMs");
    }

    public function evalFadeAt():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.evalFadeAt");
    }

    public function rebuildFadeStateForTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.rebuildFadeStateForTime");
    }

    public function rebuildTransientCameraFxForTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.rebuildTransientCameraFxForTime");
    }

    public function rebuildBadAppleStateForTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.rebuildBadAppleStateForTime");
    }

    public function updateFadeCamerasFx():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.updateFadeCamerasFx");
    }

    public function updateScreenShakeFx():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.updateScreenShakeFx");
    }

    public function parseEventsJson():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.parseEventsJson");
    }

    public function tryInitMusic():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.tryInitMusic");
    }

    public function loadVocals():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.loadVocals");
    }

    public function tryDirectVocalLoad():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.tryDirectVocalLoad");
    }

    public function loadSongNotes():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.loadSongNotes");
    }

    public function loadSongByName():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.loadSongByName");
    }

    public function syncVocalsToMusic():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.syncVocalsToMusic");
    }

    public function pauseVocals():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.pauseVocals");
    }

    public function loadStageAssetDirectory():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.loadStageAssetDirectory");
    }

    public function loadCustomEvents():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.loadCustomEvents");
    }

    public function loadCameraOffsets():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.loadCameraOffsets");
    }

    public function clearStage():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.clearStage");
    }

    public function loadStage():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.loadStage");
    }

    public function refreshStageForegroundSprites():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.refreshStageForegroundSprites");
    }

    public function ensureStageForegroundSpritesOnTop():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.ensureStageForegroundSpritesOnTop");
    }

    public function insertCharacterAtSameLayer():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.insertCharacterAtSameLayer");
    }

    public function reloadStage():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.reloadStage");
    }

    public function loadCharacters():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.loadCharacters");
    }

    public function setEditorAnimSpeed():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.setEditorAnimSpeed");
    }

    public function captureDefaultCharacterNames():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.captureDefaultCharacterNames");
    }

    public function resetCharactersToDefaults():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.resetCharactersToDefaults");
    }

    public function resetBadAppleEffect():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.resetBadAppleEffect");
    }

    public function ensureBadAppleBG():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.ensureBadAppleBG");
    }

    public function rebuildCharacterStateForTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.rebuildCharacterStateForTime");
    }

    public function reloadCharacters():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.reloadCharacters");
    }

    public function repositionCharacters():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.repositionCharacters");
    }

    public function createChartGrid():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.createChartGrid");
    }

    public function generateStrumNotes():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.generateStrumNotes");
    }

    public function updateChartGrid():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.updateChartGrid");
    }

    public function rebuildChartEventSprites():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.rebuildChartEventSprites");
    }

    public function getGroupedEventLabelText():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getGroupedEventLabelText");
    }

    public function getEventLabelText():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getEventLabelText");
    }

    public function updateEventTextLabel():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.updateEventTextLabel");
    }

    public function updateChartEventSprites():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.updateChartEventSprites");
    }

    public function makeUI():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.makeUI");
    }

    public function addEventAtTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.addEventAtTime");
    }

    public function addEvent():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.addEvent");
    }

    public function addPlayAnimationEvent():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.addPlayAnimationEvent");
    }

    public function addCameraZoomEvent():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.addCameraZoomEvent");
    }

    public function duplicateSelectedEvent():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.duplicateSelectedEvent");
    }

    public function navigateStackedEvent():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.navigateStackedEvent");
    }

    public function addEventToStack():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.addEventToStack");
    }

    public function removeEventFromStack():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.removeEventFromStack");
    }

    public function removeSelectedEvent():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.removeSelectedEvent");
    }

    public function sortEvents():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.sortEvents");
    }

    public function getEventsAtSameTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getEventsAtSameTime");
    }

    public function getUniqueEventTimes():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getUniqueEventTimes");
    }

    public function getEventsAtTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getEventsAtTime");
    }

    public function getFirstEventIndexAtTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getFirstEventIndexAtTime");
    }

    public function getMaxEventTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getMaxEventTime");
    }

    public function refreshMaxTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.refreshMaxTime");
    }

    public function rebuildNextEventIndex():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.rebuildNextEventIndex");
    }

    public function runInitialEvents():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.runInitialEvents");
    }

    public function ensureSelectedVisible():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.ensureSelectedVisible");
    }

    public function findEventAtCurrentTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.findEventAtCurrentTime");
    }

    public function scrollToCurrentTimeEvent():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.scrollToCurrentTimeEvent");
    }

    public function updateEventList():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.updateEventList");
    }

    public function updateSelectedEventUI():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.updateSelectedEventUI");
    }

    public function getEventsTabGroup():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getEventsTabGroup");
    }

    public function addValueUIElement():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.addValueUIElement");
    }

    public function removeValueUIElement():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.removeValueUIElement");
    }

    public function regenerateParamUI():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.regenerateParamUI");
    }

    public function destroyEventValueUI():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.destroyEventValueUI");
    }

    public function changeEventValue():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.changeEventValue");
    }

    public function getEventValue():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getEventValue");
    }

    public function setEventUIValues():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.setEventUIValues");
    }

    public function formatTime():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.formatTime");
    }

    public function formatTimeShort():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.formatTimeShort");
    }

    public function runEventsBetween():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.runEventsBetween");
    }

    public function runNotesBetween():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.runNotesBetween");
    }

    public function rebuildNextNoteIndex():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.rebuildNextNoteIndex");
    }

    public function triggerNoteSing():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.triggerNoteSing");
    }

    public function applyCameraZoom():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.applyCameraZoom");
    }

    public function saveCameraState():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.saveCameraState");
    }

    public function restoreCameraState():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.restoreCameraState");
    }

    public function createSnapshot():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.createSnapshot");
    }

    public function applySnapshot():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.applySnapshot");
    }

    public function saveToHistory():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.saveToHistory");
    }

    public function preloadSingleCharacter():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.preloadSingleCharacter");
    }

    public function preloadCharactersFromEvents():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.preloadCharactersFromEvents");
    }

    public function handleChangeCharacter():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.handleChangeCharacter");
    }

    public function getCharacterByTarget():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.getCharacterByTarget");
    }

    public function focusChar():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.focusChar");
    }

    public function buildEventsArray():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.buildEventsArray");
    }

    public function saveEvents():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.saveEvents");
    }

    public function onSaveComplete():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.onSaveComplete");
    }

    public function onSaveCancel():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.onSaveCancel");
    }

    public function onSaveError():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.onSaveError");
    }

    public function saveEventsDialog():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.saveEventsDialog");
    }

    public function loadEventsDialog():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.loadEventsDialog");
    }

    public function onLoadSelect():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.onLoadSelect");
    }

    public function onLoadComplete():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.onLoadComplete");
    }

    public function onLoadCancel():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.onLoadCancel");
    }

    public function onLoadError():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.onLoadError");
    }

    public function updateCharacterAnimations():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.updateCharacterAnimations");
    }

    public function makeCharacterSing():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.makeCharacterSing");
    }

    public function beatHit():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.beatHit");
    }

    public function sectionHit():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.sectionHit");
    }

    public function moveCameraSection():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.moveCameraSection");
    }

    public function moveCameraToGirlfriend():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.moveCameraToGirlfriend");
    }

    public function moveCamera():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.moveCamera");
    }

    public function startLuasForEvent():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.startLuasForEvent");
    }

    public function callOnLuas():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.callOnLuas");
    }

    public function resetLuaScripts():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.resetLuaScripts");
    }

    public function boot():Dynamic {
        throw new haxe.Exception("TODO EventEditorState.boot");
    }

}
