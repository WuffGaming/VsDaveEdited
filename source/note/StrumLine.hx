package note;


import flixel.FlxG;
import flixel.math.FlxMath;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.group.FlxGroup.FlxTypedGroup;

import note.*;
import Character;

// this is meant to be easily upgradable and all that crap
// right now its just what i had but in a separate class
// used in PlayState

@:access(PlayState)
class StrumLine extends FlxTypedGroup<StrumNote> {

    public var directions:Array<String> = ['singLEFT', 'singDOWN', 'singUP', 'singRIGHT'];

    public var characters:Array<Character>;

    public var character:Character;

    public var notes:FlxTypedGroup<Note> = new FlxTypedGroup<Note>();
    public var unspawnNotes:Array<Note> = [];

    public var cpu:Bool = false;
    
    public var isPlayer:Bool = false; // technically temporary but i really doubt i'm ever going to try to make my own chart format so whatever

    public var keyCount:Int = 4; // ditto

    public var notePosition:Int = 50;

    public var controls:Controls = null;

    public var perfectMode:Bool = false;

    public function new(?notes:Array<Note>, ?characters:Array<Character>, ?isPlayer:Bool = false) {
        super(0);

        this.unspawnNotes = notes;
        this.characters = characters;
        character = characters[0];

        // im sure this wont cause ANY confusion!
        this.isPlayer = isPlayer;
        this.cpu = isPlayer;
        
        validateNotes(this.unspawnNotes);

        PlayState.instance.add(this.notes);
        this.notes.camera = PlayState.instance.camHUD;
        controls = PlayState.instance.controls;
    }

    function validateNotes(notes:Array<Note>) {
        for (note in unspawnNotes) {
            if (isPlayer && !note.mustPress) { 
                note.kill();
                unspawnNotes.remove(note);
                note.destroy();
            }
            else if (!isPlayer && note.mustPress) { 
                note.kill();
                unspawnNotes.remove(note);
                note.destroy();
            }
        }
    }

    public function removeNote(note:Note) {
        note.kill();
		notes.remove(note, true);
		note.destroy();
    }

    override function update(elapsed:Float) {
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
                if (daNote.linkedStrumNote == null) daNote.linkedStrumNote = members[0];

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
                    if(!character.nativelyPlayable)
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
                    character.playAnim(singAnim + altAnim, true);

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

                    character.holdTimer = 0;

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
                            noteMiss(daNote.noteData);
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
        if (!PlayState.instance.inCutscene && isPlayer)
			keyShit();
    }

    public function noteMiss(direction:Int = 1):Void
	{
		if (!character.isStunned && isPlayer)
		{
			var healthDetriment = 0.04;
			var scoreDetriment = 10;
			var missDetriment = 1;
			var gfSad:Bool = true;
			var loseCombo:Bool = true;
			var missSound:Bool = true;
			var missAnimation:Bool = true;
			var updateAccuracyOnMiss:Bool = true;

			PlayState.instance.scriptPack.callScripts("onMiss", [healthDetriment, scoreDetriment, missDetriment, gfSad, loseCombo, missSound, missAnimation, updateAccuracyOnMiss]);
			PlayState.instance.health -= healthDetriment;
			if (PlayState.instance.combo > 5 && PlayState.gf.animOffsets.exists('sad') && gfSad)
			{
				PlayState.gf.playAnim('sad');
			}
			if (loseCombo) PlayState.instance.combo = 0;
			PlayState.instance.misses += missDetriment;

			PlayState.instance.songScore -= scoreDetriment;

			if (missSound) FlxG.sound.play(Paths.soundRandom('missnote', 1, 3), FlxG.random.float(0.1, 0.2));

			if (missAnimation) {
				if (character.animation.getByName("singLEFTmiss") == null) {
                    character.color = 0xFF000084;
                }
                //'LEFT', 'DOWN', 'UP', 'RIGHT'
                var fuckingDumbassBullshitFuckYou:String;
                fuckingDumbassBullshitFuckYou = directions[Math.round(Math.abs(direction)) % 4];
                if(!character.nativelyPlayable)
                {
                    switch(directions[Math.round(Math.abs(direction)) % 4])
                    {
                        case 'singLEFT':
                            fuckingDumbassBullshitFuckYou = 'singRIGHT';
                        case 'singRIGHT':
                            fuckingDumbassBullshitFuckYou = 'singLEFT';
                    }
                }
                character.playAnim(fuckingDumbassBullshitFuckYou + (character.animation.getByName("singLEFTmiss") == null ? '' : 'miss'), true);
			}
			if (updateAccuracyOnMiss) PlayState.instance.updateAccuracy();
		}
	}

    function noteCheck(keyP:Bool, note:Note):Void // sorry lol
	{
		if (keyP)
		{
			goodNoteHit(note);
		}
		else if (!PlayState.theFunne)
		{
			badNoteCheck(note);
		}
	}

	function goodNoteHit(note:Note):Void
	{
		if (!note.wasGoodHit)
		{
			PlayState.instance.scriptPack.callScripts("onPlayerHit", [note]);
			PlayState.instance.scriptPack.callScripts('onNoteHit', [note]);
			if (!note.isSustainNote)
			{
				PlayState.instance.popUpScore(note.strumTime, note.noteData);
				if (Settings.data.donoteclick)
				{
					FlxG.sound.play(Paths.sound('note_click'));
				}
				PlayState.instance.combo += 1;

			}
			else
				PlayState.instance.totalNotesHit += 1;

			if (note.isSustainNote)
				PlayState.instance.health += 0.004;
			else
				PlayState.instance.health += 0.023;

			//'LEFT', 'DOWN', 'UP', 'RIGHT'
			var fuckingDumbassBullshitFuckYou:String;
            fuckingDumbassBullshitFuckYou = directions[Math.round(Math.abs(note.noteData)) % 4];
            if(!character.nativelyPlayable)
            {
                switch(directions[Math.round(Math.abs(note.noteData)) % 4])
                {
                    case 'singLEFT':
                        fuckingDumbassBullshitFuckYou = 'singRIGHT';
                    case 'singRIGHT':
                        fuckingDumbassBullshitFuckYou = 'singLEFT';
                }
            }
            character.playAnim(fuckingDumbassBullshitFuckYou, true);

			forEach(function(spr:StrumNote)
			{
				if (Math.abs(note.noteData) == spr.ID)
				{
					spr.playAnim('confirm', true);
				}
			});

			note.wasGoodHit = true;
			PlayState.instance.vocals.volume = 1;

			if (!note.isSustainNote)
			{
				removeNote(note);
			}

			PlayState.instance.updateAccuracy();
		}
	}

    function badNoteCheck(note:Note = null)
	{
		// just double pasting this shit cuz fuk u
		// REDO THIS SYSTEM!
		if (note != null)
		{
			if(note.mustPress && note.finishedGenerating)
			{
				noteMiss(note.noteData);
			}
			return;
		}
		var upP = controls.UP_P;
		var rightP = controls.RIGHT_P;
		var downP = controls.DOWN_P;
		var leftP = controls.LEFT_P;

		if (leftP)
			noteMiss(0);
		if (upP)
			noteMiss(2);
		if (rightP)
			noteMiss(3);
		if (downP)
			noteMiss(1);
		PlayState.instance.updateAccuracy();
	}

	var upHold:Bool = false;
	var downHold:Bool = false;
	var rightHold:Bool = false;
	var leftHold:Bool = false;

	private function keyShit():Void
	{
		// HOLDING
		var up = controls.UP;
		var right = controls.RIGHT;
		var down = controls.DOWN;
		var left = controls.LEFT;

		var upP = controls.UP_P;
		var rightP = controls.RIGHT_P;
		var downP = controls.DOWN_P;
		var leftP = controls.LEFT_P;

		var upR = controls.UP_R;
		var rightR = controls.RIGHT_R;
		var downR = controls.DOWN_R;
		var leftR = controls.LEFT_R;

		var controlArray:Array<Bool> = [leftP, downP, upP, rightP];

		// FlxG.watch.addQuick('asdfa', upP);
		if ((upP || rightP || downP || leftP) && !character.isStunned && PlayState.instance.generatedMusic && isPlayer)
		{
			character.holdTimer = 0;

			var possibleNotes:Array<Note> = [];

			var ignoreList:Array<Int> = [];

			notes.forEachAlive(function(daNote:Note)
			{
				if (daNote.canBeHit && daNote.mustPress && !daNote.tooLate && !daNote.wasGoodHit && !daNote.isSustainNote && daNote.finishedGenerating)
				{
					possibleNotes.push(daNote);
				}
			});

			possibleNotes.sort((a, b) -> Std.int(a.noteData - b.noteData)); //sorting twice is necessary as far as i know
			haxe.ds.ArraySort.sort(possibleNotes, function(a, b):Int {
				var notetypecompare:Int = Std.int(a.noteData - b.noteData);

				if (notetypecompare == 0)
				{
					return Std.int(a.strumTime - b.strumTime);
				}
				return notetypecompare;
			});

			

			if (possibleNotes.length > 0)
			{
				var daNote = possibleNotes[0];

				if (perfectMode)
					noteCheck(true, daNote);

				// Jump notes
				var lasthitnote:Int = -1;
				var lasthitnotetime:Float = -1;

				for (note in possibleNotes) 
				{
					if (controlArray[note.noteData % 4])
					{
						if (lasthitnotetime > Conductor.songPosition - Conductor.safeZoneOffset
							&& lasthitnotetime < Conductor.songPosition + (Conductor.safeZoneOffset * 0.2)) //reduce the past allowed barrier just so notes close together that aren't jacks dont cause missed inputs
						{
							if ((note.noteData % 4) == (lasthitnote % 4))
							{
								continue; //the jacks are too close together
							}
						}
						lasthitnote = note.noteData;
						lasthitnotetime = note.strumTime;
						goodNoteHit(note);
					}
				}
				
				if (!daNote.isSustainNote && daNote.wasGoodHit)
				{
					removeNote(daNote);
				}
			}
			else if (!PlayState.theFunne)
			{
				if(!PlayState.instance.inCutscene)
					badNoteCheck(null);
			}
		}

		if ((up || right || down || left) && PlayState.instance.generatedMusic)
		{
			notes.forEachAlive(function(daNote:Note)
			{
				if (daNote.canBeHit && daNote.mustPress && daNote.isSustainNote)
				{
					switch (daNote.noteData)
					{
						// NOTES YOU ARE HOLDING
						case 2:
							if (up || upHold)
								goodNoteHit(daNote);
						case 3:
							if (right || rightHold)
								goodNoteHit(daNote);
						case 1:
							if (down || downHold)
								goodNoteHit(daNote);
						case 0:
							if (left || leftHold)
								goodNoteHit(daNote);
					}
				}
			});
		}

		if (character.holdTimer > Conductor.stepCrochet * 4 * 0.001 && !up && !down && !right && !left)
		{
			if (character.animation.curAnim.name.startsWith('sing') && !character.animation.curAnim.name.endsWith('miss'))
			{
				character.dance();
			}
		}

		forEach(function(spr:StrumNote)
		{
			switch (spr.ID)
			{
				case 2:
					if (upP && spr.animation.curAnim.name != 'confirm')
					{
						spr.playAnim('pressed');
					}
					if (upR)
					{
						spr.playAnim('static');
					}
				case 3:
					if (rightP && spr.animation.curAnim.name != 'confirm')
						spr.playAnim('pressed');
					if (rightR)
					{
						spr.playAnim('static');
					}
				case 1:
					if (downP && spr.animation.curAnim.name != 'confirm')
						spr.playAnim('pressed');
					if (downR)
					{
						spr.playAnim('static');
					}
				case 0:
					if (leftP && spr.animation.curAnim.name != 'confirm')
						spr.playAnim('pressed');
					if (leftR)
					{
						spr.playAnim('static');
					}
			}
		});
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