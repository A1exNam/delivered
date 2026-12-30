class_name CargoContact
extends RefCounted

# Screen-space support for a painted load. The simulator still uses its
# original bodies, rotation, contacts and timing for every delivery.
const STREET:=612.0
const APPROACH:=120.0

# Keep one bit per source pixel while the district is loaded. On the Web
# this avoids reading a whole sheet back from the GPU during a throw.
static func mask_for(image:Image)->BitMap:
	var mask:=BitMap.new()
	mask.create_from_image_alpha(image,.48)
	return mask

# Only points on the convex hull can touch a flat road. A region can
# contain several disconnected shapes (feet, wheels, a detached lid).
static func hull(texture:Texture2D)->PackedVector2Array:
	if texture.has_meta(&"contact_hull"):return texture.get_meta(&"contact_hull")
	var mask:BitMap
	var rect:=Rect2i(Vector2i.ZERO,Vector2i(texture.get_size()))
	if texture is AtlasTexture and texture.atlas.has_meta(&"order_mask"):
		mask=texture.atlas.get_meta(&"order_mask")
		rect.position=Vector2i(texture.region.position)
	else:
		mask=mask_for(texture.get_image())
	var points:=PackedVector2Array()
	for polygon in mask.opaque_to_polygons(rect,.2):
		points.append_array(polygon)
	var edge:=Geometry2D.convex_hull(points) if not points.is_empty() else PackedVector2Array()
	var center:=texture.get_size()*.5
	for i in edge.size():edge[i]-=center
	texture.set_meta(&"contact_hull",edge)
	return edge

static func bottom(sprite:Sprite2D)->float:
	var deepest:=-INF
	var transform:=sprite.transform
	for point in hull(sprite.texture):
		deepest=maxf(deepest,(transform*point).y)
	return deepest

# Ease the offset in over the final part of a fall so the impact itself
# never teleports a tall or inverted illustration. Move all layers together.
static func align(sprites:Array[Sprite2D],first:int,end:int,foot:float)->void:
	if foot<=STREET-APPROACH:return
	var edge:=-INF
	for i in range(first,end):
		if sprites[i].modulate.a>.1:edge=maxf(edge,bottom(sprites[i]))
	if not is_finite(edge):return
	var target:=minf(STREET,foot)
	var dy:=(target-edge)*smoothstep(STREET-APPROACH,STREET,target)
	for i in range(first,end):sprites[i].position.y+=minf(dy,STREET-edge)
