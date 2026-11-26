package massive.animation.group.inout;
import massive.animation.group.GroupAnimationInOut;

/**
 * ...
 * @author Matse
 */
class Pause extends GroupAnimationInOut
{
	private static var _POOL:Array<Pause> = new Array<Pause>();
	
	public static function fromPool(id:String):Pause
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new Pause(id);
	}
	
	public var duration:Float;
	
	private var _time:Float;

	public function new(id:String) 
	{
		super(id);
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	override public function start(skipFirstDelay:Bool, startTime:Float = 0.0):Void
	{
		this._time = startTime;
	}
	
	override public function advanceTime(time:Float):Void
	{
		this._time += time;
		if (this._time >= this.duration) complete();
	}
	
	public function clone():GroupAnimationInOut
	{
		var anim:Pause = fromPool(this.id);
		
		anim.duration = this.duration;
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void
	{
		if (json.duration != null) this.duration = json.duration;
	}
	
	private function setFromPool(id:String):Pause
	{
		this.id = id;
		return this;
	}
	
}