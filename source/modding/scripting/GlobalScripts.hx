package modding.scripting;

// this handles global scripts lol

import modding.scripting.HScriptPack;
import flixel.FlxG;
import flixel.FlxState;

class GlobalScripts {
    public static var globalPack:HScriptPack;

    public static function init() {
        globalPack = new HScriptPack(Assets.readDirectory("assets/global/", ['.hx', '.hxc'], false), true);

        //focus gained/lost
        FlxG.signals.focusGained.add(function(){
            globalPack.callScripts('focusGained');
        });

        FlxG.signals.focusLost.add(function(){
            globalPack.callScripts('focusLost');
        });

        //game resized
        FlxG.signals.gameResized.add(function(width:Int, height:Int){
            globalPack.callScripts('gameResized', [width, height]);
        });

        //pre/post game reset
        FlxG.signals.preGameReset.add(function(){
            globalPack.callScripts('preGameReset');
        });

        FlxG.signals.postGameReset.add(function(){
            globalPack.callScripts('postGameReset');
        });

        //pre/post game start
        FlxG.signals.preGameStart.add(function(){
            globalPack.callScripts('preGameStart');
        });
        
        FlxG.signals.postGameStart.add(function(){
            globalPack.callScripts('postGameStart');
        });

        //pre/post state create
        FlxG.signals.preStateSwitch.add(function(){
            globalPack.callScripts('preStateSwitch');
        });

        FlxG.signals.postStateSwitch.add(function(){
            globalPack.callScripts('postStateSwitch');
        });
        
        //pre/post update
        FlxG.signals.preUpdate.add(function(){
            globalPack.callScripts('preUpdate', [FlxG.elapsed]);
            globalPack.callScripts('update', [FlxG.elapsed]);
        });

        FlxG.signals.postUpdate.add(function(){
            globalPack.callScripts('postUpdate', [FlxG.elapsed]);
        });

        //pre/post draw
        FlxG.signals.preDraw.add(function(){
            globalPack.callScripts('preDraw');
        });

         FlxG.signals.postDraw.add(function(){
            globalPack.callScripts('postDraw');
        });
        
        // preStateCreate/create stuff
        FlxG.signals.preStateCreate.add(function(state:FlxState){
            globalPack.callScripts('preStateCreate', [state]);
        });
        
    }
}