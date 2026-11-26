package massive.animation.group.inout;

import massive.animation.group.GroupAnimationInOut;

/**
 * ...
 * @author Matse
 */
class VisibilityOut extends GroupAnimationInOut 
{
	private static var _POOL:Array<VisibilityOut> = new Array<VisibilityOut>();
	
	public static function fromPool(id:String):VisibilityOut
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new VisibilityOut(id);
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
	
	override public function skip():Void
	{
		super.skip();
		
		for (i in 0...this.numObjects)
		{
			this._imgs[i].visible = false;
		}
	}
	
	override public function advanceTime(time:Float):Void 
	{
		super.advanceTime(time);
		
		for (i in this._firstChar...this._lastChar)
		{
			this._imgs[i].visible = false;
		}
		this._firstChar = this._lastChar;
		
		if (this._firstChar == this.numObjects) complete();
	}
	
	public function clone():GroupAnimationInOut
	{
		var anim:VisibilityOut = fromPool(this.id);
		
		super.cloneTo(anim);
		
		return anim;
	}
	
	private function setFromPool(id:String):VisibilityOut
	{
		this.id = id;
		return this;
	}
	
}