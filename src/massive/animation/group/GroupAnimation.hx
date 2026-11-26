package massive.animation.group;
import massive.animation.group.AnimObject;
import massive.display.Img;
#if flash
import openfl.Vector;
#end
import starling.animation.IAnimatable;
import starling.animation.Transitions;
import starling.events.Event;
import starling.events.EventDispatcher;

/**
 * ...
 * @author Matse
 */
abstract class GroupAnimation extends EventDispatcher implements IAnimatable
{
	public var id(default, null):String;
	public var isComplete(default, null):Bool;
	public var numObjects(default, null):Int = 0;
	public var transition(get, set):Float->Float;
	public var transitionID(get, set):String;
	
	private var _transition:Float->Float;
	public function get_transition():Float->Float { return this._transition; }
	public function set_transition(value:Float->Float):Float->Float
	{
		if (this._transition == value) return value;
		this._transitionID = null;
		return this._transition = value;
	}
	
	private var _transitionID:String;
	private function get_transitionID():String { return this._transitionID; }
	private function set_transitionID(value:String):String
	{
		if (this._transitionID == value) return value;
		if (value == null)
		{
			this._transition = null;
		}
		else
		{
			this._transition = Transitions.getTransition(value);
		}
		return this._transitionID = value;
	}
	
	#if flash
	private var _animObjects:Vector<AnimObject> = new Vector<AnimObject>();
	private var _imgs:Vector<Img>;
	#else
	private var _animObjects:Array<AnimObject> = new Array<AnimObject>();
	private var _imgs:Array<Img>;
	#end
	
	public function new(id:String) 
	{
		super();
		this.id = id;
	}
	
	public function clear():Void
	{
		this.isComplete = false;
		this.numObjects = 0;
		
		if (this._animObjects.length != 0)
		{
			#if flash
			AnimObject.toPoolVector(this._animObjects);
			this._animObjects.length = 0;
			#else
			AnimObject.toPoolArray(this._animObjects);
			this._animObjects.resize(0);
			#end
		}
		this._imgs = null;
		
		this._transition = null;
		this._transitionID = null;
	}
	
	abstract public function pool():Void;
	
	abstract public function skip():Void;
	
	private function complete():Void
	{
		this.isComplete = true;
		dispatchEventWith(Event.COMPLETE);
	}
	
	abstract public function advanceTime(time:Float):Void;
	
	public function loadJson(json:Dynamic):Void
	{
		if (json.transition != null) this.transitionID = json.transition;
	}
	
	public function toJson(json:Dynamic = null):Dynamic
	{
		if (json == null) json = {};
		
		if (this._transitionID != null) json.transition = this._transitionID;
		
		return json;
	}
	
}