var workingStages:Array<String> = ['daveHouse', 'daveHouseNight', 'farm-night', 'farm', 'farm-sunset', 'polygonizedVoid', 'unfairVoid'];
var excludeSongs:Array<String> = ['bonus-song'];
var dadHitQueue:Bool = false;
var enabledScript:Bool = false;

function postCreate() {
    if (workingStages.contains(PlayState.curStage) && !excludeSongs.contains(PlayState.SONG.song.toLowerCase())) {
        enabledScript = true;
        PlayState.instance.autoZoomCam = false;
    } 
}

function onDadHit() {
	if (enabledScript)
		dadHitQueue = true;
}

function onPlayerHit() {
	if (enabledScript)
		dadHitQueue = false;
}

function beatHit() {
	if (enabledScript)
        PlayState.instance.focusOnDadGlobal = dadHitQueue;
		PlayState.instance.ZoomCam(dadHitQueue);
}