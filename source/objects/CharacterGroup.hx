package objects;

import flixel.group.FlxGroup.FlxTypedGroup;
import objects.Character;

// this group contains multiple characters and makes interacting with them easier.
class CharacterGroup extends FlxTypedGroup<Character> {
    
    // Main focus Character
    public var curCharacter(get, set):Character;
    public function get_curCharacter():Character return members[0];
    public function set_curCharacter(char:Character):Character return members[0] = char;

    public function new(?starterCharacter:Character) {
        super();
        if (starterCharacter != null) add(starterCharacter);
    }

    public function clearCharacters() {
        forEachAlive((char:Character) -> {
            remove(char, true);
            char.destroy();
        });
    }

    public function playAnim(animName:String, force:Bool = false, reversed:Bool = false, frame:Int = 0):Void {
        for(character in members) character.playAnim(animName, force, reversed, frame);
    }

    public function playAnimSpecific(char:String, animName:String, force:Bool = false, reversed:Bool = false, frame:Int = 0):Void {
        for(character in members) 
            if (character.curCharacter == char) character.playAnim(animName, force, reversed, frame);
    }

    public function dance() {
        for(character in members) character.dance();
    }
}