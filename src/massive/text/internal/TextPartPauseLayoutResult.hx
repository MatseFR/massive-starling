package massive.text.internal;
import massive.display.Clip;
import massive.display.Img;
import massive.display.MassiveDisplay;
#if flash
import openfl.Vector;
#end
import starling.textures.Texture;

/**
 * ...
 * @author Matse
 */
class TextPartPauseLayoutResult extends TextPartLayoutResult 
{
	private static var _POOL:Array<TextPartPauseLayoutResult> = new Array<TextPartPauseLayoutResult>();
	
	public static function fromPool():TextPartPauseLayoutResult
	{
		return _POOL.length != 0 ? _POOL.pop() : new TextPartPauseLayoutResult();
	}
	
	public function new() 
	{
		super();
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	#if flash
	public function getImages(display:MassiveDisplay, datas:Vector<Img>, imgStorage:Vector<Img>, clipStorage:Vector<Clip>, addedTextures:Vector<Texture>, animationEnabled:Bool):Void
	#else
	public function getImages(display:MassiveDisplay, datas:Array<Img>, imgStorage:Array<Img>, clipStorage:Array<Clip>, addedTextures:Array<Texture>, animationEnabled:Bool):Void
	#end
	{
		// nothing here
	}
	
}