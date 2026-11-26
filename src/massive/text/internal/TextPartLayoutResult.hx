package massive.text.internal;
import massive.display.Clip;
import massive.display.Img;
import massive.display.MassiveDisplay;
#if flash
import openfl.Vector;
#end
import massive.animation.group.GroupAnimationInOutSet;
import massive.animation.group.GroupAnimationRepeatSet;
import starling.textures.Texture;

/**
 * ...
 * @author Matse
 */
abstract class TextPartLayoutResult
{
	public var animation:GroupAnimationRepeatSet = new GroupAnimationRepeatSet();
	public var animationIn:GroupAnimationInOutSet = new GroupAnimationInOutSet();
	public var animationOut:GroupAnimationInOutSet = new GroupAnimationInOutSet();
	public var elementLocations(default, null):Array<ElementLocation> = new Array<ElementLocation>();
	public var textSpeed(get, set):Float;
	public var textureIndex:Int = -1;
	
	private var _textSpeed:Float = 1.0;
	private function get_textSpeed():Float { return this._textSpeed; }
	private function set_textSpeed(value:Float):Float
	{
		this.animationIn.timeScale = value;
		this.animationOut.timeScale = value;
		return this._textSpeed = value;
	}
	
	#if flash
	private var _animImgs:Vector<Img> = new Vector<Img>();
	#else
	private var _animImgs:Array<Img> = new Array<Img>();
	#end
	
	public function new() 
	{
		this.animationIn.owner = this;
		this.animationOut.owner = this;
	}
	
	public function clear():Void
	{
		this.animation.clear();
		this.animationIn.clear();
		this.animationIn.owner = this;
		this.animationOut.clear();
		this.animationOut.owner = this;
		this.elementLocations.resize(0);
		this._textSpeed = 1.0;
		this.textureIndex = -1;
		
		#if flash
		this._animImgs.length = 0;
		#else
		this._animImgs.resize(0);
		#end
	}
	
	abstract public function pool():Void;
	
	#if flash
	abstract public function getImages(display:MassiveDisplay, datas:Vector<Img>, imgStorage:Vector<Img>, clipStorage:Vector<Clip>, addedTextures:Vector<Texture>, animationEnabled:Bool):Void;
	#else
	abstract public function getImages(display:MassiveDisplay, datas:Array<Img>, imgStorage:Array<Img>, clipStorage:Array<Clip>, addedTextures:Array<Texture>, animationEnabled:Bool):Void;
	#end
	
}