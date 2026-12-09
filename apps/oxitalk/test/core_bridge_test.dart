import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oxitalk/src/features/chat/document_viewer.dart';
import 'package:oxitalk/src/matrix/api/matrix.dart';
import 'package:oxitalk/src/rust/api.dart';

import 'support/rust_core.dart';

void main() {
  setUpAll(initRustCore);

  test('the Rust core answers through the bridge', () {
    expect(coreVersion(), '0.1.43');
  });

  test(
    'the core reads an HTML file without its script and remote image',
    () async {
      final html = utf8.encode(
        '<html><head><script>alert(1)</script></head><body>'
        '<h1>Hi</h1><img src="https://t.example/x.gif" alt="logo">'
        '<a href="https://ok.example">ok</a></body></html>',
      );
      final content = await const RustDocumentReader().read(
        Uint8List.fromList(html),
        DocumentFormat.html,
      );
      final blocks = (content as RichDocument).blocks;
      final spans = blocks.expand((b) => b.spans);
      final text = spans.map((s) => s.text).join();
      expect(blocks.first.kind, isA<HeadingBlock>());
      expect(text, isNot(contains('alert')));
      expect(text, contains('logo'));
      expect(spans.map((s) => s.link).nonNulls, ['https://ok.example']);
    },
  );
}
