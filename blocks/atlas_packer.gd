class_name AtlasPacker extends Object

static func pack(pieces: Array[Image], sheet_size: Vector2i) -> Result:
	var sheet := Image.create_empty(sheet_size.x, sheet_size.y, false, Image.FORMAT_RGBA8)
	
	var pieces_size := pieces.size()
	
	var result := Result.new()
	result.image = sheet
	result.rects.resize(pieces_size)
	
	var cursor := Vector2i.ZERO
	var row_height: int = 0
	
	for i: int in pieces_size:
		var piece: Image = pieces[i]
		
		if piece.is_compressed():
			piece.decompress()
		if piece.get_format() != Image.Format.FORMAT_RGBA8:
			piece.convert(Image.FORMAT_RGBA8)
			
		var piece_size := piece.get_size()
		if piece_size.x > sheet_size.x or piece_size.y > sheet_size.y:
			push_error("Слишком маленький размер атласа %s для куска %s" % [sheet_size, piece_size])
			return null
			
		if cursor.x + piece_size.x > sheet_size.x:
			cursor.x = 0
			cursor.y += row_height
			row_height = 0
		if cursor.y + piece_size.y > sheet_size.y:
			push_error("Место в атласе закончилось")
			return null
			
		var piece_rect := Rect2i(Vector2i.ZERO, piece_size)
		sheet.blit_rect(piece, piece_rect, cursor)
		
		var sheet_rect := Rect2i(cursor, piece_size)
		result.rects[i] = sheet_rect
		
		cursor.x += piece_size.x
		row_height = maxi(row_height, piece_size.y)
		
	return result


class Result extends RefCounted:
	var image: Image
	var rects: Array[Rect2]
