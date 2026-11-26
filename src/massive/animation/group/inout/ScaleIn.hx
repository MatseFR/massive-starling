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
class ScaleIn extends GroupAnimationInOut
{
	private static var _POOL:Array<ScaleIn> = new Array<ScaleIn>();
	
	public static function fromPool(id:String):ScaleIn
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new ScaleIn(id);
	}
	
	public var scaleStart:Float = 0.0;
	public var scaleEnd:Float = 1.0;
	
	private var _scaleDiff:Float;
	
	public function new(id:String) 
	{
		super(id);
		this.charDelay = 0.05;
		this.charDuration = 0.2;
	}
	
	override public function clear():Void
	{
		super.clear();
		
		this.scaleStart = 0.0;
		this.scaleEnd = 1.0;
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
		
		this._scaleDiff = this.scaleEnd - this.scaleStart;
		
		for (i in 0...this.numObjects)
		{
			this._animObjects[i].value1 = this._imgs[i].scale;
			this._imgs[i].scale *= this.scaleStart;
		}
	}
	
	override public function skip():Void
	{
		super.skip();
		
		for (i in 0...this.numObjects)
		{
			this._imgs[i].scale = this._animObjects[i].value1 * this.scaleEnd;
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
			progress = obj.time / charDuration;
			if (progress < 1.0)
			{
				this._imgs[i].scale = obj.value1 * (this.scaleStart + this._scaleDiff * this._transition(progress));
			}
			else
			{
				this._imgs[i].scale = obj.value1 * this.scaleEnd;
				++this._firstChar;
			}
		}
		
		if (this._firstChar == this.numObjects) complete();
	}
	
	public function clone():GroupAnimationInOut
	{
		var anim:ScaleIn = fromPool(this.id);
		
		anim.scaleStart = this.scaleStart;
		anim.scaleEnd = this.scaleEnd;
		
		super.cloneTo(anim);
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void
	{
		super.loadJson(json);
		
		if (json.scaleStart != null) this.scaleStart = json.scaleStart;
		if (json.scaleEnd != null) this.scaleEnd = json.scaleEnd;
	}
	
	private function setFromPool(id:String):ScaleIn
	{
		this.id = id;
		return this;
	}
	
}