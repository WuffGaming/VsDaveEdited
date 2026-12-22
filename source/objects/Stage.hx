package objects;

import modding.scripting.HScriptPack;
import flixel.FlxSprite;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.group.FlxGroup;
import dave.DaveSprite;

class Stage extends FlxGroup {
    public var propNames:Map<String, Dynamic> = new Map<String, Dynamic>();

    public var cameraZoom:Float = 1.05;

    public var scriptPack:HScriptPack;

    public var name:String;

    public function new(name:String, ?offsets:Bool = true) {
        super();
        scriptPack = new HScriptPack([Paths.file('data/stages/${name}.hx'), Paths.file('data/stages/${name}.hxc')]);
        
        scriptPack.setScripts("add", add);
		scriptPack.setScripts("remove", remove);
		scriptPack.setScripts("insert", insert);

		scriptPack.callScripts("create");
        generateStage(name);
        if (PlayState.instance != null && offsets) {
            generatePlayStateOffsets(name);
        }
        scriptPack.setScripts("curStage", name);
        scriptPack.setScripts("propNames", propNames);
        scriptPack.setScripts("getProp", getProp);
        scriptPack.setScripts("addProp", addProp);
    }

    override function update(elapsed:Float) {
        scriptPack.callScripts("update", [elapsed]);
        scriptPack.callScripts("postUpdate", [elapsed]);
    }

    public function generateStage(name) {
        var data:StageData;
        
        if (Assets.exists(Paths.json('stages/$name'))) {
            data = cast Paths.loadJSON('stages/$name');
            this.name = name;
        }
        else if (Assets.exists(Paths.json('stages/daveHouse'))) {
            data = cast Paths.loadJSON('stages/daveHouse');
            this.name = 'daveHouse';
        }
        else return;
        
        scriptPack.callScripts("onParseFile", [data]);
        cameraZoom = data.cameraZoom;
        scriptPack.setScripts("cameraZoom", cameraZoom);
        for (prop in data.props)
        {
            var propSprite:DaveSprite = new DaveSprite(prop.position[0], prop.position[1]);
            if (prop.animations != null)
            {
                propSprite.loadFrames(prop.path);
                if (propSprite.frames != null)
                    for (anim in prop.animations)
                    {
                        var offset = anim.offset == null ? [0,0] : anim.offset;
                        var frameRate = anim.frameRate == null ? 24 : anim.frameRate;
                        var looped = anim.looped == null ? false : anim.looped;
                        var flipx = anim.flipX == null ? false : anim.flipX;
                        var flipy = anim.flipY == null ? false : anim.flipY;
                        var useLabel = anim.label == null ? false : anim.label;

                        if (!propSprite.isAnimate) {
                            if (anim.indices != null)
                                propSprite.animation.addByIndices(anim.name, anim.prefix, anim.indices, "", frameRate, looped, flipx, flipy);
                            else
                                propSprite.animation.addByPrefix(anim.name, anim.prefix, frameRate, looped, flipx, flipy);
                        }
                        else {
                            if (useLabel) {
                                if (anim.indices != null)
                                    propSprite.anim.addByFrameLabelIndices(anim.name, anim.prefix, anim.indices, frameRate, looped, flipx, flipy);
                                else
                                    propSprite.anim.addByFrameLabel(anim.name, anim.prefix, frameRate, looped, flipx, flipy);
                            }
                            else {
                                if (anim.indices != null)
                                    propSprite.anim.addBySymbolIndices(anim.name, anim.prefix, anim.indices, frameRate, looped, flipx, flipy);
                                else
                                    propSprite.anim.addBySymbol(anim.name, anim.prefix, frameRate, looped, flipx, flipy);
                            }
                        }
                        propSprite.addOffset(anim.name, anim.offset[0], anim.offset[1]);
                    }
            }
            else
            {
                propSprite.loadGraphic(Paths.image(prop.path));
            }

            if (prop.antialiasing != null)
                propSprite.antialiasing = prop.antialiasing;
            else
                propSprite.antialiasing = true;
            if (prop.scale != null)
                propSprite.scale.set(prop.scale[0], prop.scale[1]);

            if (prop.graphicSize != null)
                propSprite.setGraphicSize(Std.int(propSprite.width * prop.graphicSize));

            if (prop.scroll != null)
                propSprite.scrollFactor.set(prop.scroll[0], prop.scroll[1]);

            if (prop.visible != null)
                propSprite.visible = prop.visible;

            if (prop.flipX != null)
                propSprite.flipX = prop.flipX;

            if (prop.flipY != null)
                propSprite.flipY = prop.flipY;

            if (prop.alpha != null)
                propSprite.alpha = prop.alpha;

            propSprite.updateHitbox();
            addProp(propSprite, prop.name);
        }
        scriptPack.callScripts("postParseFile", [data]);
    }

    public function generatePlayStateOffsets(name) {
        var data:StageData;
        
        if (Assets.exists(Paths.json('stages/$name')))
            data = cast Paths.loadJSON('stages/$name');
        else if (Assets.exists(Paths.json('stages/daveHouse')))
            data = cast Paths.loadJSON('stages/daveHouse');
        else return;

        scriptPack.setScripts("onPlayStateOffsets", [data]);
        if (data.bfOffset != null)
        {
            PlayState.boyfriend.x += data.bfOffset[0];
            PlayState.boyfriend.y += data.bfOffset[1];
        }
        if (data.gfOffset != null)
        {
            PlayState.gf.x += data.gfOffset[0];
            PlayState.gf.y += data.gfOffset[1];
        }
        if (data.dadOffset != null)
        {
            PlayState.dad.x += data.dadOffset[0];
            PlayState.dad.y += data.dadOffset[1];
        }
        // scroll overrides
        if (data.bfScroll != null)
        {
            PlayState.boyfriend.scrollFactor.x = data.bfScroll[0];
            PlayState.boyfriend.scrollFactor.x = data.bfScroll[1];
        }
        if (data.gfScroll != null)
        {
            PlayState.gf.scrollFactor.x = data.gfScroll[0];
            PlayState.gf.scrollFactor.x = data.gfScroll[1];
        }
        if (data.dadScroll != null)
        {
            PlayState.dad.scrollFactor.x = data.dadScroll[0];
            PlayState.dad.scrollFactor.x = data.dadScroll[1];
        }
        scriptPack.setScripts("postPlayStateOffsets", [data]);
    }

    public function addProp(prop:Dynamic, ?name:String = null):Void
	{
		if (name != null)
		{
			propNames.set(name, prop);
		}
		this.add(prop);
        scriptPack.setScripts(name, prop);
	}

    public function getProp(prop):Dynamic
	{
		return this.propNames.get(prop);
	}
}

typedef StageData =
{
	var cameraZoom:Float; // Path to the character's asset.

	// Offsets are added into the current character positions.
	var bfOffset:Array<Float>;
	var gfOffset:Array<Float>;
	var dadOffset:Array<Float>;
	var bfScroll:Array<Float>;
	var gfScroll:Array<Float>;
	var dadScroll:Array<Float>;

	var props:Array<SpriteDefs.PropData>; // Array of all props.
}