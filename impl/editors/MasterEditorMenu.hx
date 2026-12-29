package states.editors;

// 反编译移植：方法名与顺序来自官方 exe；方法体来自 /home/user/psych-1.0.4/source/states/editors/MasterEditorMenu.hx 的同名方法（逐字搬运，未做语义改写）。
// 命中 1 / 1，未命中 0（见文件尾 TODO）。

class MasterEditorMenu {
    	function changeDirectory(change:Int = 0)
    	{
    		FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);
    
    		curDirectory += change;
    
    		if(curDirectory < 0)
    			curDirectory = directories.length - 1;
    		if(curDirectory >= directories.length)
    			curDirectory = 0;
    	
    		WeekData.setDirectoryFromWeek();
    		if(directories[curDirectory] == null || directories[curDirectory].length < 1)
    			directoryTxt.text = '< No Mod Directory Loaded >';
    		else
    		{
    			Mods.currentModDirectory = directories[curDirectory];
    			directoryTxt.text = '< Loaded Mod Directory: ' + Mods.currentModDirectory + ' >';
    		}
    		directoryTxt.text = directoryTxt.text.toUpperCase();
    	}

}
