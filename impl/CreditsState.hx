package states;

// 反编译移植：方法名与顺序来自官方 exe；方法体来自 /home/user/psych-1.0.4/source/states/CreditsState.hx 的同名方法（逐字搬运，未做语义改写）。
// 命中 1 / 1，未命中 0（见文件尾 TODO）。

class CreditsState {
    	function pushModCreditsToList(folder:String)
    	{
    		var creditsFile:String = Paths.mods(folder + '/data/credits.txt');
    		
    		#if TRANSLATIONS_ALLOWED
    		//trace('/data/credits-${ClientPrefs.data.language}.txt');
    		var translatedCredits:String = Paths.mods(folder + '/data/credits-${ClientPrefs.data.language}.txt');
    		#end
    
    		if (#if TRANSLATIONS_ALLOWED (FileSystem.exists(translatedCredits) && (creditsFile = translatedCredits) == translatedCredits) || #end FileSystem.exists(creditsFile))
    		{
    			var firstarray:Array<String> = File.getContent(creditsFile).split('\n');
    			for(i in firstarray)
    			{
    				var arr:Array<String> = i.replace('\\n', '\n').split("::");
    				if(arr.length >= 5) arr.push(folder);
    				creditsStuff.push(arr);
    			}
    			creditsStuff.push(['']);
    		}
    	}

}
