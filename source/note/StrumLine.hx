package note;


import flixel.FlxG;
import flixel.math.FlxMath;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.group.FlxGroup.FlxTypedGroup;

import note.*;
import Character;

// this is meant to be easily upgradable and all that crap
// right now its just what i had but in a separate class f

class StrumLine extends FlxTypedGroup<StrumNote> {

    public var directions:Array<String> = ['singLEFT', 'singDOWN', 'singUP', 'singRIGHT'];

    public var characters:Array<Character>;

    public var notes:FlxTypedGroup<Note> = new FlxTypedGroup<Note>();
    public var unspawnNotes:Array<Note> = [];

    public var cpu:Bool = false;
    
    public var isPlayer:Bool = false; // technically temporary but i really doubt i'm ever going to try to make my own chart format so whatever

    public var keyCount:Int = 4; // ditto

    public var notePosition:Int = 50;

    public function new(?notes:Array<Note>, ?characters:Array<Character>, ?isPlayer:Bool = false) {
        super(0);

        this.unspawnNotes = notes;
        this.characters = characters;

        // im sure this wont cause ANY confusion!
        this.isPlayer = isPlayer;
        this.cpu = isPlayer;
        
        validateNotes(this.unspawnNotes);

        if (FlxG.state is PlayState) {
            PlayState.instance.add(this.notes);
            this.notes.camera = PlayState.instance.camHUD;
        }
    }

    function validateNotes(notes:Array<Note>) {
        for (note in notes) {
            if (isPlayer && !note.mustPress) { 
                removeNote(note);
            }
            else if (!isPlayer && note.mustPress) { 
                removeNote(note);
            }
        }
    }

    public function removeNote(note:Note) {
        note.kill();
		notes.remove(note, true);
		note.destroy();
    }

    override function update(elapsed:Float) {
        if (FlxG.state is PlayState) {
            if (unspawnNotes[0] != null)
            {
                if (unspawnNotes[0].strumTime - Conductor.songPosition < 1500)
                {
                    var dunceNote:Note = unspawnNotes[0];
                    notes.add(dunceNote);
                    dunceNote.finishedGenerating = true;

                    var index:Int = unspawnNotes.indexOf(dunceNote);
                    unspawnNotes.splice(index, 1);
                }
            }
            if (PlayState.instance.generatedMusic) {
                notes.forEachAlive(function(daNote:Note) {
                    if (daNote.linkedStrumNote == null) return;

                    daNote.x = daNote.linkedStrumNote.x;

                    if (daNote.y > FlxG.height)
                    {
                        daNote.active = false;
                        daNote.visible = false;
                    }
                    else
                    {
                        daNote.visible = true;
                        daNote.active = true;
                    }

                    var strumY = daNote.linkedStrumNote.y;

                    if (PlayState.downscroll)
                        daNote.y = (strumY - (Conductor.songPosition - daNote.strumTime) * (-0.45 * FlxMath.roundDecimal(PlayState.SONG.speed * daNote.scrollSpeed, 2)));
                    else
                        daNote.y = (strumY - (Conductor.songPosition - daNote.strumTime) * (0.45 * FlxMath.roundDecimal(PlayState.SONG.speed * daNote.scrollSpeed, 2)));

                    if (daNote.isSustainNote)
                        daNote.clip(daNote.linkedStrumNote);

                    if (cpu && daNote.wasGoodHit)
                    {
                        var altAnim:String = "";

                        if (PlayState.SONG.notes[Math.floor(PlayState.instance.curStep / 16)] != null)
                        {
                            if (PlayState.SONG.notes[Math.floor(PlayState.instance.curStep / 16)].altAnim)
                                altAnim = '-alt';
                        }

                        //'LEFT', 'DOWN', 'UP', 'RIGHT'
                        var singAnim:String;
                        singAnim = directions[Math.round(Math.abs(daNote.noteData)) % keyCount];
                        if(!PlayState.dad.nativelyPlayable)
                        {
                            switch(directions[Math.round(Math.abs(daNote.noteData)) % keyCount])
                            {
                                case 'singLEFT':
                                    singAnim = 'singRIGHT';
                                case 'singRIGHT':
                                    singAnim = 'singLEFT';
                            }
                        }

                        PlayState.instance.scriptPack.callScripts('onDadHit', [daNote]);
                        PlayState.instance.scriptPack.callScripts('onNoteHit', [daNote]);
                        PlayState.dad.playAnim(singAnim + altAnim, true);

                        if (cpu) {
                            forEach(function(sprite:StrumNote) {
                            if (Math.abs(Math.round(Math.abs(daNote.noteData)) % 4) == sprite.ID)
                                {
                                    sprite.playAnim('confirm', true);

                                    sprite.animation.onFinish.add(function(name:String)
                                    {
                                        sprite.playAnim('static', true);
                                    });
                                }
                            });
                        }

                        PlayState.dad.holdTimer = 0;

                        if (PlayState.SONG.needsVoices)
                            PlayState.instance.vocals.volume = 1;

                        if (!daNote.isSustainNote)
                        {
                            removeNote(daNote);
                        }
                    }

                    if (PlayState.downscroll ? (daNote.y >= strumY * 1.5) : (daNote.y <= strumY * 1.5))
                    {
                        if (daNote.isSustainNote && daNote.wasGoodHit)
                        {
                           removeNote(daNote);
                        }
                        else
                        {
                            if (daNote.mustPress && (daNote.tooLate || !daNote.wasGoodHit))
                            {
                                PlayState.instance.noteMiss(daNote.noteData);
                                PlayState.instance.health -= 0.075;
                                PlayState.instance.vocals.volume = 0;
                            }

                            if (!daNote.isSustainNote) {
                                removeNote(daNote);
                            }
                        }
                    }
                });
            }
        }
    }

    public function generateStaticArrows() {
        for (i in 0...keyCount)
		{
			var babyArrow:StrumNote = new StrumNote(0, notePosition);
			var style = characters[0].noteStyle;

			babyArrow.frames = Paths.getSparrowAtlas('ui/game/notes/' + style);
			babyArrow.animation.addByPrefix('green', 'arrowUP');
			babyArrow.animation.addByPrefix('blue', 'arrowDOWN');
			babyArrow.animation.addByPrefix('purple', 'arrowLEFT');
			babyArrow.animation.addByPrefix('red', 'arrowRIGHT');

			babyArrow.antialiasing = true;
			babyArrow.setGraphicSize(Std.int(babyArrow.width * 0.7));

			switch (Math.abs(i) % 4)
			{
				case 0:
					babyArrow.x += Note.swagWidth * 0;
					babyArrow.animation.addByPrefix('static', 'arrowLEFT');
					babyArrow.animation.addByPrefix('pressed', 'left press', 24, false);
					babyArrow.animation.addByPrefix('confirm', 'left confirm', 24, false);
				case 1:
					babyArrow.x += Note.swagWidth * 1;
					babyArrow.animation.addByPrefix('static', 'arrowDOWN');
					babyArrow.animation.addByPrefix('pressed', 'down press', 24, false);
					babyArrow.animation.addByPrefix('confirm', 'down confirm', 24, false);
				case 2:
					babyArrow.x += Note.swagWidth * 2;
					babyArrow.animation.addByPrefix('static', 'arrowUP');
					babyArrow.animation.addByPrefix('pressed', 'up press', 24, false);
					babyArrow.animation.addByPrefix('confirm', 'up confirm', 24, false);
				case 3:
					babyArrow.x += Note.swagWidth * 3;
					babyArrow.animation.addByPrefix('static', 'arrowRIGHT');
					babyArrow.animation.addByPrefix('pressed', 'right press', 24, false);
					babyArrow.animation.addByPrefix('confirm', 'right confirm', 24, false);
			}
			babyArrow.updateHitbox();
			babyArrow.scrollFactor.set();

			babyArrow.y -= 10;
			babyArrow.alpha = 0;
			babyArrow.ID = i;

			add(babyArrow);
            
            FlxTween.tween(babyArrow, {y: babyArrow.y + 10, alpha: 1}, 1, {ease: FlxEase.circOut, startDelay: 0.5 + (0.2 * i)});


			babyArrow.playAnim('static');
			babyArrow.x += 50;
			//babyArrow.x += ((FlxG.width / 2) * player); // do this in post Lol
		}
        for (note in unspawnNotes) {
            note.linkedStrumNote = members[note.noteData % keyCount];
            note.visualShit();
        };
    }
}