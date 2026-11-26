package massive.animation.group;

import massive.animation.group.GroupAnimationRepeat;
import massive.display.Img;
#if flash
import openfl.Vector;
#end
import starling.animation.IAnimatable;
import starling.animation.Transitions;
import starling.events.EventDispatcher;

/**
 * ...
 * @author Matse
 */
class GroupAnimationRepeatSet extends EventDispatcher implements IAnimatable
{
	private static var _POOL:Array<GroupAnimationRepeatSet> = new Array<GroupAnimationRepeatSet>();
	
	public static function fromPool():GroupAnimationRepeatSet
	{
		return _POOL.length != 0 ? _POOL.pop() : new GroupAnimationRepeatSet();
	}
	
	public var hasAnimation(get, never):Bool;
	public var numAnimations(get, never):Int;
	public var owner:Dynamic;
	public var timeScale:Float = 1.0;
	
	private function get_hasAnimation():Bool { return this._animations.length != 0; }
	
	private function get_numAnimations():Int { return this._animations.length; }
	
	private var _animations:Array<GroupAnimationRepeat> = new Array<GroupAnimationRepeat>();
	private var _animationsMap:Map<String, GroupAnimationRepeat> = new Map<String, GroupAnimationRepeat>();
	private var _numComplete:Int;

	public function new() 
	{
		super();
		
	}
	
	public function clear():Void
	{
		this.owner = null;
		this.timeScale = 1.0;
		
		for (i in 0...this._animations.length)
		{
			this._animations[i].pool();
		}
		this._animations.resize(0);
		this._animationsMap.clear();
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	public function add(animation:GroupAnimationRepeat):Void
	{
		this._animations[this._animations.length] = animation;
		this._animationsMap.set(animation.id, animation);
	}
	
	#if flash
	public function init(imgs:Vector<Img>):Void
	#else
	public function init(imgs:Array<Img>):Void
	#end
	{
		for (i in 0...this._animations.length)
		{
			this._animations[i].init(imgs);
		}
	}
	
	public function start():Void
	{
		if (this._animations.length != 0)
		{
			this._numComplete = 0;
			
			for (i in 0...this._animations.length)
			{
				this._animations[i].start();
			}
		}
	}
	
	public function skip():Void
	{
		for (i in 0...this._animations.length)
		{
			this._animations[i].skip();
		}
	}
	
	public function advanceTime(time:Float):Void
	{
		time *= this.timeScale;
		for (i in 0...this._animations.length)
		{
			this._animations[i].advanceTime(time);
		}
	}
	
	public function clone(toGroup:GroupAnimationRepeatSet = null):GroupAnimationRepeatSet
	{
		if (toGroup == null) toGroup = fromPool();
		
		for (i in 0...this._animations.length)
		{
			toGroup.add(this._animations[i].clone());
		}
		
		return toGroup;
	}
	
	public function fromJson(json:Dynamic):Void
	{
		var animData:Array<Dynamic> = json.anims;
		if (animData == null) return;
		
		var duration:Float = 0.0;
		var hasDuration:Bool = json.duration != null;
		if (hasDuration) duration = json.duration;
		
		var numRepeats:Int = 0;
		var hasNumRepeats:Bool = json.numRepeats != null;
		if (hasNumRepeats) numRepeats = json.numRepeats;
		
		var repeatDelay:Float = 0.0;
		var hasRepeatDelay:Bool = json.repeatDelay != null;
		if (hasRepeatDelay) repeatDelay = json.repeatDelay;
		
		var transition:Float->Float = null;
		var hasTransition:Bool = json.transition != null;
		if (hasTransition) transition = Transitions.getTransition(json.transition);
		
		var transitionReverse:Float->Float = null;
		var hasTransitionReverse:Bool = json.transitionReverse != null;
		if (hasTransitionReverse) transitionReverse = Transitions.getTransition(json.transitionReverse);
		
		var anim:GroupAnimationRepeat;
		var node:Dynamic;
		var count:Int = animData.length;
		for (i in 0...count)
		{
			node = animData[i];
			anim = MassiveAnimation.getGroupAnimationRepeat(node.id);
			if (hasDuration) anim.duration = duration;
			if (hasNumRepeats) anim.numRepeats = numRepeats;
			if (hasRepeatDelay) anim.repeatDelay = repeatDelay;
			if (hasTransition) anim.transition = transition;
			if (hasTransitionReverse) anim.transitionReverse = transitionReverse;
			anim.loadJson(node);
			add(anim);
		}
	}
	
	public function loadJsonParams(json:Dynamic):Void
	{
		var anim:GroupAnimationRepeat;
		var count:Int;
		
		var duration:Float = 0.0;
		var hasDuration:Bool = json.duration != null;
		if (hasDuration) duration = json.duration;
		
		var numRepeats:Int = 0;
		var hasNumRepeats:Bool = json.numRepeats != null;
		if (hasNumRepeats) numRepeats = json.numRepeats;
		
		var repeatDelay:Float = 0.0;
		var hasRepeatDelay:Bool = json.repeatDelay != null;
		if (hasRepeatDelay) repeatDelay = json.repeatDelay;
		
		var transition:Float->Float = null;
		var hasTransition:Bool = json.transition != null;
		if (hasTransition) transition = Transitions.getTransition(json.transition);
		
		if (hasDuration || hasNumRepeats || hasRepeatDelay || hasTransition)
		{
			count = this._animations.length;
			for (i in 0...count)
			{
				anim = this._animations[i];
				if (hasDuration) anim.duration = duration;
				if (hasNumRepeats) anim.numRepeats = numRepeats;
				if (hasRepeatDelay) anim.repeatDelay = repeatDelay;
				if (hasTransition) anim.transition = transition;
			}
		}
		
		var animData:Array<Dynamic> = json.anims;
		if (animData == null) return;
		
		var node:Dynamic;
		count = animData.length;
		for (i in 0...count)
		{
			node = animData[i];
			anim = this._animationsMap.get(node.id);
			anim.loadJson(node);
		}
	}
	
}