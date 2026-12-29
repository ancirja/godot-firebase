//
// © 2026-present Firebase Team https://github.com/firebase-team
//

#import "FirestoreDocument.h"

#import "VariantConversion.h"

#include "core/object/class_db.h"
#include "core/variant/array.h"

// ---------------------------------------------------------------------------
// Data key constants
// ---------------------------------------------------------------------------

static const String GFBCollectionProperty = "collection";
static const String GFBDocumentIdProperty = "document_id";
static const String GFBDocumentDataProperty = "document_data";
static const String GFBIsFromCacheProperty = "is_from_cache";
static const String GFBHasPendingWritesProperty = "has_pending_writes";

// ---------------------------------------------------------------------------

@interface FirestoreDocument ()
@property(nonatomic, assign) Dictionary data;
@end

@implementation FirestoreDocument

- (instancetype)initWithCollection:(NSString *)collection
						documentId:(NSString *)documentId
					  documentData:(nullable void *)documentData {
	self = [super init];
	if (self) {
		_data = Dictionary();
		self.collection = collection;
		self.documentId = documentId;
		if (documentData != nullptr) {
			_data[GFBDocumentDataProperty] = *(Dictionary *)documentData;
		}
	}
	return self;
}

- (instancetype)initWithDictionary:(Dictionary)dictionary {
	// Route through the designated initialiser so the object is fully
	// initialised before we overwrite _data directly.
	self = [self initWithCollection:@"" documentId:@"" documentData:nullptr];
	if (self) {
		_data = dictionary;
	}
	return self;
}

- (instancetype)init {
	return [self initWithCollection:@"" documentId:@"" documentData:nullptr];
}

// ---------------------------------------------------------------------------
// Properties
// ---------------------------------------------------------------------------

- (NSString *)collection {
	return _data.has(GFBCollectionProperty)
			? [NSString stringWithUTF8String:((String)_data[GFBCollectionProperty]).utf8().get_data()]
			: @"";
}

- (void)setCollection:(NSString *)collection {
	if (collection != nil) {
		_data[GFBCollectionProperty] = String::utf8([collection UTF8String]);
	}
}

- (NSString *)documentId {
	return _data.has(GFBDocumentIdProperty)
			? [NSString stringWithUTF8String:((String)_data[GFBDocumentIdProperty]).utf8().get_data()]
			: @"";
}

- (void)setDocumentId:(NSString *)documentId {
	if (documentId != nil) {
		_data[GFBDocumentIdProperty] = String::utf8([documentId UTF8String]);
	}
}

- (BOOL)isFromCache {
	return _data.has(GFBIsFromCacheProperty) ? (bool)_data[GFBIsFromCacheProperty] : NO;
}

- (void)setIsFromCache:(BOOL)isFromCache {
	_data[GFBIsFromCacheProperty] = (bool)isFromCache;
}

- (BOOL)hasPendingWrites {
	return _data.has(GFBHasPendingWritesProperty) ? (bool)_data[GFBHasPendingWritesProperty] : NO;
}

- (void)setHasPendingWrites:(BOOL)hasPendingWrites {
	_data[GFBHasPendingWritesProperty] = (bool)hasPendingWrites;
}

- (void *)documentData {
	if (!_data.has(GFBDocumentDataProperty)) {
		_data[GFBDocumentDataProperty] = Dictionary();
	}
	return (void *)&_data[GFBDocumentDataProperty];
}

- (void)setDocumentData:(void *)documentData {
	if (documentData != nullptr) {
		_data[GFBDocumentDataProperty] = *(Dictionary *)documentData;
	}
}

- (void *)getRawData {
	return (void *)&_data;
}

// ---------------------------------------------------------------------------
// Swift / Firebase interop
// ---------------------------------------------------------------------------

- (NSDictionary<NSString *, id> *)documentDataAsDictionary {
	if (!_data.has(GFBDocumentDataProperty)) {
		return @{};
	}
	id result = GFBVariantToNSObject(_data[GFBDocumentDataProperty]);
	return [result isKindOfClass:[NSDictionary class]] ? result : @{};
}

- (void)populateDocumentData:(NSDictionary<NSString *, id> *)dictionary {
	if (dictionary != nil) {
		_data[GFBDocumentDataProperty] = GFBNSObjectToVariant(dictionary);
	}
}

@end
