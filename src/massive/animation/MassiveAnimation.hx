package massive.animation;
import massive.animation.group.GroupAnimationInOut;
import massive.animation.group.GroupAnimationRepeat;

/**
 * ...
 * @author Matse
 */
class MassiveAnimation 
{

	public static var animations(default, null):AnimationCollection = new AnimationCollection();
	
	private static var _groupAnimationInOutFactories:Map<String, String->GroupAnimationInOut> = new Map<String, String->GroupAnimationInOut>();
	private static var _groupAnimationRepeatFactories:Map<String, String->GroupAnimationRepeat> = new Map<String, String->GroupAnimationRepeat>();
	
	// IN OUT animation
	public static function getGroupAnimationInOut(id:String):GroupAnimationInOut
	{
		return _groupAnimationInOutFactories.get(id)(id);
	}
	
	public static function getGroupAnimationInOutFactory(id:String):String->GroupAnimationInOut
	{
		return _groupAnimationInOutFactories.get(id);
	}
	
	public static function hasGroupAnimationInOutFactory(id:String):Bool
	{
		return _groupAnimationInOutFactories.exists(id);
	}
	
	public static function registerGroupAnimationInOutFactory(id:String, factory:String->GroupAnimationInOut):Void
	{
		_groupAnimationInOutFactories.set(id, factory);
	}
	
	public static function unregisterGroupAnimationInOutFactory(id:String):Void
	{
		_groupAnimationInOutFactories.remove(id);
	}
	//\IN OUT animation
	
	// REPEAT animation
	public static function getGroupAnimationRepeat(id:String):GroupAnimationRepeat
	{
		return _groupAnimationRepeatFactories.get(id)(id);
	}
	
	public static function getGroupAnimationRepeatFactory(id:String):String->GroupAnimationRepeat
	{
		return _groupAnimationRepeatFactories.get(id);
	}
	
	public static function hasGroupAnimationRepeatFactory(id:String):Bool
	{
		return _groupAnimationRepeatFactories.exists(id);
	}
	
	public static function registerGroupAnimationRepeatFactory(id:String, factory:String->GroupAnimationRepeat):Void
	{
		_groupAnimationRepeatFactories.set(id, factory);
	}
	
	public static function unregisterGroupAnimationRepeatFactory(id:String):Void
	{
		_groupAnimationRepeatFactories.remove(id);
	}
	//\REPEAT animation
	
}