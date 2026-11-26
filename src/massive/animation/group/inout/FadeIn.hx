package massive.animation.group.inout;
import massive.animation.group.AnimObject;
import massive.animation.group.GroupAnimationInOut;
import massive.display.Img;
#if flash
import openfl.Vector;
#end

/**
 * ...
 * @author Matse
 */
class FadeIn extends GroupAnimationInOut 
{
	private static var _POOL:Array<FadeIn> = new Array<FadeIn>();
	
	public static function fromPool(id:String):FadeIn
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new FadeIn(id);
	}
	
	public var alphaStart:Float = 0.0;
	public var alphaEnd:Float = 1.0;
	
	private var _alphaDiff:Float;
	
	public function new(id:String) 
	{
		super(id);
		
	}
	
	override public function clear():Void
	{
		super.clear();
		
		this.alphaStart = 0.0;
		this.alphaEnd = 1.0;
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	#if flash
	override public function init(imgs:Vector<Img>, isClips:Bool):Void
	#else
	override public function init(imgs:Array<Img>, isClips:Bool):Void
	#end
	{
		super.init(imgs, isClips);
		
		this._alphaDiff = this.alphaEnd - this.alphaStart;
		
		for (i in 0...this.numObjects)
		{
			this._imgs[i].alpha = this.alphaStart;
		}
	}
	
	override public function skip():Void
	{
		super.skip();
		
		for (i in 0...this.numObjects)
		{
			this._imgs[i].alpha = this.alphaEnd;
		}
	}
	
	override public function advanceTime(time:Float):Void
	{
		super.advanceTime(time);
		
		var obj:AnimObject;
		var progress:Float;
		for (i in this._firstChar...this._lastChar)
		{
			obj = this._animObjects[i];
			obj.time += time;
			progress = obj.time / this.charDuration;
			if (progress < 1.0)
			{
				this._imgs[i].alpha = this.alphaStart + this._alphaDiff * this._transition(progress);
			}
			else
			{
				this._imgs[i].alpha = this.alphaEnd;
				++this._firstChar;
			}
		}
		
		if (this._firstChar == this.numObjects) complete();
	}
	
	public function clone():GroupAnimationInOut
	{
		var anim:FadeIn = fromPool(this.id);
		
		anim.alphaStart = this.alphaStart;
		anim.alphaEnd = this.alphaEnd;
		
		super.cloneTo(anim);
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void
	{
		super.loadJson(json);
		
		if (json.alphaStart != null) this.alphaStart = json.alphaStart;
		if (json.alphaEnd != null) this.alphaEnd = json.alphaEnd;
	}
	
	private function setFromPool(id:String):FadeIn
	{
		this.id = id;
		return this;
	}
	
}