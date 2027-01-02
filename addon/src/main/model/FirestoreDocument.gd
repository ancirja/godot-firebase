#
# © 2026-present Godot Mobile Plugins (https://github.com/godot-mobile-plugins)
#

class_name FirestoreDocument extends RefCounted

const COLLECTION_PROPERTY := &"collection"
const DOCUMENT_ID_PROPERTY := &"document_id"
const DOCUMENT_DATA_PROPERTY := &"document_data"
const IS_FROM_CACHE_PROPERTY := &"is_from_cache"
const HAS_PENDING_WRITES_PROPERTY := &"has_pending_writes"

var _data: Dictionary


func _init(a_data: Dictionary = {}):
	_data = a_data


func get_collection() -> String:
	return _data[COLLECTION_PROPERTY] if _data.has(COLLECTION_PROPERTY) else ""


func set_collection(a_collection: String) -> FirestoreDocument:
	_data[COLLECTION_PROPERTY] = a_collection
	return self


func get_document_id() -> String:
	return _data[DOCUMENT_ID_PROPERTY]


func set_document_id(a_document_id: String) -> FirestoreDocument:
	_data[DOCUMENT_ID_PROPERTY] = a_document_id
	return self


# New documents, and Android documents that have no fields, carry no document_data.
func get_all_values() -> Dictionary:
	return _data.get(DOCUMENT_DATA_PROPERTY, {})


func set_all_values(a_document_data: Dictionary) -> FirestoreDocument:
	_data[DOCUMENT_DATA_PROPERTY] = a_document_data
	return self


func get_value(a_key):
	var fields: Dictionary = get_all_values()
	return fields[a_key] if fields.has(a_key) else null


func set_value(a_key, a_value) -> FirestoreDocument:
	# Indexing the missing key of a new document would throw, so test it with has().
	if not _data.has(DOCUMENT_DATA_PROPERTY):
		_data[DOCUMENT_DATA_PROPERTY] = {}
	_data[DOCUMENT_DATA_PROPERTY][a_key] = a_value
	return self


## Whether the fields came from the copy kept on the device instead of the server, as when the device
## is offline. Only documents from get_document() and track_document() tell; any other returns false.
func is_from_cache() -> bool:
	return _data.get(IS_FROM_CACHE_PROPERTY, false)


## Whether the fields include writes from this device that the server has not confirmed yet. Only
## documents from get_document() and track_document() tell; any other returns false.
func has_pending_writes() -> bool:
	return _data.get(HAS_PENDING_WRITES_PROPERTY, false)


func get_raw_data() -> Dictionary:
	return _data
