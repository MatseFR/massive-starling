package massive.animation.group.inout;
import massive.animation.group.GroupAnimationInOut;
import massive.display.Img;
#if flash
import openfl.Vector;
#end

/**
 * ...
 * @author Matse
 */
class VisibilityIn extends GroupAnimationInOut 
{
	private static var _POOL:Array<VisibilityIn> = new Array<VisibilityIn>();
	
	public static function fromPool(id:String):VisibilityIn
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new VisibilityIn(id);
	}
	
	public function new(id:String) 
	{
		super(id);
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
		
		for (i in 0...this.numObjects)
		{
			this._imgs[i].visible = false;
		}
	}
	
	override public function skip():Void
	{
		super.skip();
		
		for (i in 0...this.numObjects)
		{
			this._imgs[i].visible = true;
		}
	}
	
	override public function advanceTime(time:Float):Void 
	{
		super.advanceTime(time);
		
		for (i in this._firstChar...this._lastChar)
		{
			this._imgs[i].visible = true;
		}
		this._firstChar = this._lastChar;
		
		if (this._firstChar == this.numObjects) complete();
	}
	
	public function clone():GroupAnimationInOut
	{
		var anim:VisibilityIn = fromPool(this.id);
		
		super.cloneTo(anim);
		
		return anim;
	}
	
	private function setFromPool(id:String):VisibilityIn
	{
		this.id = id;
		return this;
	}
	
}