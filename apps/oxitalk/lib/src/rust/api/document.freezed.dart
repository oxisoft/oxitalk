// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DocumentPreview {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPreview);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DocumentPreview()';
}


}

/// @nodoc
class $DocumentPreviewCopyWith<$Res>  {
$DocumentPreviewCopyWith(DocumentPreview _, $Res Function(DocumentPreview) __);
}


/// Adds pattern-matching-related methods to [DocumentPreview].
extension DocumentPreviewPatterns on DocumentPreview {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DocumentPreview_Text value)?  text,TResult Function( DocumentPreview_Rich value)?  rich,TResult Function( DocumentPreview_Binary value)?  binary,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DocumentPreview_Text() when text != null:
return text(_that);case DocumentPreview_Rich() when rich != null:
return rich(_that);case DocumentPreview_Binary() when binary != null:
return binary(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DocumentPreview_Text value)  text,required TResult Function( DocumentPreview_Rich value)  rich,required TResult Function( DocumentPreview_Binary value)  binary,}){
final _that = this;
switch (_that) {
case DocumentPreview_Text():
return text(_that);case DocumentPreview_Rich():
return rich(_that);case DocumentPreview_Binary():
return binary(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DocumentPreview_Text value)?  text,TResult? Function( DocumentPreview_Rich value)?  rich,TResult? Function( DocumentPreview_Binary value)?  binary,}){
final _that = this;
switch (_that) {
case DocumentPreview_Text() when text != null:
return text(_that);case DocumentPreview_Rich() when rich != null:
return rich(_that);case DocumentPreview_Binary() when binary != null:
return binary(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String text,  bool truncated)?  text,TResult Function( List<RichBlock> blocks,  String source,  bool truncated)?  rich,TResult Function()?  binary,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DocumentPreview_Text() when text != null:
return text(_that.text,_that.truncated);case DocumentPreview_Rich() when rich != null:
return rich(_that.blocks,_that.source,_that.truncated);case DocumentPreview_Binary() when binary != null:
return binary();case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String text,  bool truncated)  text,required TResult Function( List<RichBlock> blocks,  String source,  bool truncated)  rich,required TResult Function()  binary,}) {final _that = this;
switch (_that) {
case DocumentPreview_Text():
return text(_that.text,_that.truncated);case DocumentPreview_Rich():
return rich(_that.blocks,_that.source,_that.truncated);case DocumentPreview_Binary():
return binary();}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String text,  bool truncated)?  text,TResult? Function( List<RichBlock> blocks,  String source,  bool truncated)?  rich,TResult? Function()?  binary,}) {final _that = this;
switch (_that) {
case DocumentPreview_Text() when text != null:
return text(_that.text,_that.truncated);case DocumentPreview_Rich() when rich != null:
return rich(_that.blocks,_that.source,_that.truncated);case DocumentPreview_Binary() when binary != null:
return binary();case _:
  return null;

}
}

}

/// @nodoc


class DocumentPreview_Text extends DocumentPreview {
  const DocumentPreview_Text({required this.text, required this.truncated}): super._();
  

 final  String text;
 final  bool truncated;

/// Create a copy of DocumentPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentPreview_TextCopyWith<DocumentPreview_Text> get copyWith => _$DocumentPreview_TextCopyWithImpl<DocumentPreview_Text>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPreview_Text&&(identical(other.text, text) || other.text == text)&&(identical(other.truncated, truncated) || other.truncated == truncated));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,truncated);
}

@override
String toString() {
    return 'DocumentPreview.text(text: $text, truncated: $truncated)';
}


}

/// @nodoc
abstract mixin class $DocumentPreview_TextCopyWith<$Res> implements $DocumentPreviewCopyWith<$Res> {
  factory $DocumentPreview_TextCopyWith(DocumentPreview_Text value, $Res Function(DocumentPreview_Text) _then) = _$DocumentPreview_TextCopyWithImpl;
@useResult
$Res call({
 String text, bool truncated
});




}
/// @nodoc
class _$DocumentPreview_TextCopyWithImpl<$Res>
    implements $DocumentPreview_TextCopyWith<$Res> {
  _$DocumentPreview_TextCopyWithImpl(this._self, this._then);

  final DocumentPreview_Text _self;
  final $Res Function(DocumentPreview_Text) _then;

/// Create a copy of DocumentPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,Object? truncated = null,}) {
  return _then(DocumentPreview_Text(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,truncated: null == truncated ? _self.truncated : truncated // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class DocumentPreview_Rich extends DocumentPreview {
  const DocumentPreview_Rich({required  List<RichBlock> blocks, required this.source, required this.truncated}): _blocks = blocks,super._();
  

 final  List<RichBlock> _blocks;
 List<RichBlock> get blocks {
  if (_blocks is EqualUnmodifiableListView) return _blocks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blocks);
}

 final  String source;
 final  bool truncated;

/// Create a copy of DocumentPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentPreview_RichCopyWith<DocumentPreview_Rich> get copyWith => _$DocumentPreview_RichCopyWithImpl<DocumentPreview_Rich>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPreview_Rich&&const DeepCollectionEquality().equals(other.blocks, _blocks)&&(identical(other.source, source) || other.source == source)&&(identical(other.truncated, truncated) || other.truncated == truncated));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_blocks),source,truncated);
}

@override
String toString() {
    return 'DocumentPreview.rich(blocks: $blocks, source: $source, truncated: $truncated)';
}


}

/// @nodoc
abstract mixin class $DocumentPreview_RichCopyWith<$Res> implements $DocumentPreviewCopyWith<$Res> {
  factory $DocumentPreview_RichCopyWith(DocumentPreview_Rich value, $Res Function(DocumentPreview_Rich) _then) = _$DocumentPreview_RichCopyWithImpl;
@useResult
$Res call({
 List<RichBlock> blocks, String source, bool truncated
});




}
/// @nodoc
class _$DocumentPreview_RichCopyWithImpl<$Res>
    implements $DocumentPreview_RichCopyWith<$Res> {
  _$DocumentPreview_RichCopyWithImpl(this._self, this._then);

  final DocumentPreview_Rich _self;
  final $Res Function(DocumentPreview_Rich) _then;

/// Create a copy of DocumentPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? blocks = null,Object? source = null,Object? truncated = null,}) {
  return _then(DocumentPreview_Rich(
blocks: null == blocks ? _self._blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<RichBlock>,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,truncated: null == truncated ? _self.truncated : truncated // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class DocumentPreview_Binary extends DocumentPreview {
  const DocumentPreview_Binary(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPreview_Binary);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DocumentPreview.binary()';
}


}




// dart format on
