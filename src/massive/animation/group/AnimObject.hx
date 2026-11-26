package massive.animation.group;
#if flash
import openfl.Vector;
#end

/**
 * ...
 * @author Matse
 */
class AnimObject 
{
	private static var _POOL:Array<AnimObject> = new Array<AnimObject>();
	
	public static function fromPool():AnimObject
	{
		return _POOL.length != 0 ? _POOL.pop() : new AnimObject();
	}
	
	public static function fromPoolArray(numObjects:Int, objects:Array<AnimObject> = null):Array<AnimObject>
	{
		if (objects == null) objects = new Array<AnimObject>();
		
		while (numObjects != 0)
		{
			if (_POOL.length == 0) break;
			objects[objects.length] = _POOL.pop();
			--numObjects;
		}
		
		while (numObjects != 0)
		{
			objects[objects.length] = new AnimObject();
			--numObjects;
		}
		
		return objects;
	}
	
	#if flash
	public static function fromPoolVector(numObjects:Int, objects:Vector<AnimObject> = null):Vector<AnimObject>
	{
		if (objects == null) objects = new Vector<AnimObject>();
		
		while (numObjects != 0)
		{
			if (_POOL.length == 0) break;
			objects[objects.length] = _POOL.pop();
			--numObjects;
		}
		
		while (numObjects != 0)
		{
			objects[objects.length] = new AnimObject();
			--numObjects;
		}
		
		return objects;
	}
	#end
	
	public static function toPoolArray(objects:Array<AnimObject>):Void
	{
		var count:Int = objects.length;
		for (i in 0...count)
		{
			objects[i].clear();
			_POOL[_POOL.length] = objects[i];
		}
	}
	
	#if flash
	public static function toPoolVector(objects:Vector<AnimObject>):Void
	{
		var count:Int = objects.length;
		for (i in 0...count)
		{
			objects[i].clear();
			_POOL[_POOL.length] = objects[i];
		}
	}
	#end
	
	public var complete:Bool;
	public var repeats:Int = 0;
	public var reverse:Bool;
	public var step:Int = 0;
	public var time:Float = 0.0;
	
	public var value1:Float;
	public var value2:Float;
	public var value3:Float;
	public var value4:Float;

	public function new() 
	{
		
	}
	
	public function clear():Void
	{
		this.complete = this.reverse = false;
		this.repeats = this.step = 0;
		this.time = 0.0;
	}
	
}