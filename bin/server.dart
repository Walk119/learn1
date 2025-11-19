import 'dart:io';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf/shelf.dart';
import 'package:shelf_static/shelf_static.dart';
import 'package:shelf_router/shelf_router.dart';

String generateHtmlFileList(List<String> filePaths) {
  final StringBuffer html = StringBuffer();
  
  html.writeln('<!DOCTYPE html>');
  html.writeln('<html>');
  html.writeln('<head>');
  html.writeln('  <meta charset="UTF-8">');
  html.writeln('  <title>File List</title>');
  html.writeln('  <style>');
  html.writeln('    body { font-family: Arial, sans-serif; margin: 20px; }');
  html.writeln('    h1 { color: #333; }');
  html.writeln('    ul { list-style-type: none; padding: 0; }');
  html.writeln('    li { margin: 5px 0; padding: 8px; background-color: #f5f5f5; border-radius: 4px; }');
  html.writeln('    a { text-decoration: none; color: #0066cc; }');
  html.writeln('    a:hover { text-decoration: underline; }');
  html.writeln('    .image-preview { max-width: 200px; max-height: 200px; }');
  html.writeln('  </style>');
  html.writeln('</head>');
  html.writeln('<body>');
  html.writeln('  <h1>Files List</h1>');
  html.writeln('  <ul>');
  
  for (final path in filePaths) {
    final fileName = File(path).uri.pathSegments.last;
    final fileExtension = fileName.split('.').last.toLowerCase();
    
    if (['png', 'jpg', 'jpeg', 'gif'].contains(fileExtension)) {
      // Display image preview
      html.writeln('    <li>');
      html.writeln('      <div>$fileName</div>');
      html.writeln('      <img src="/file//$path" alt="$fileName" class="image-preview" />');
      html.writeln('    </li>');
    } else {
      // Regular file link for markdown and other files
      html.writeln('    <li><a href="/file//$path" target="_blank">$fileName</a></li>');
    }
  }
  
  html.writeln('  </ul>');
  html.writeln('</body>');
  html.writeln('</html>');
  
  return html.toString();
}
Handler createDynamicHtmlHandler(String htmlContent) {
  return (Request request) {
    return Response.ok(
      htmlContent,
      headers: {'Content-Type': 'text/html; charset=utf-8'}
    );
  };
}

void main() async {
  // Create a static file handler
  final directory = Directory('D:\\work\\doc');
  List<String> files_path = [];
  directory.listSync(recursive: true).forEach((entity) {
    if (entity is File && (entity.path.endsWith('.md') || 
    ['png', 'jpg', 'jpeg', 'gif'].contains(entity.path.split('.').last.toLowerCase()))) {
      files_path.add(entity.path);
    }
  });

  final router = Router();
  router.get('/file/<path|.*>', (Request request, String path) {
    return Response.ok(
      File(path).readAsStringSync(),
      headers: {'Content-Type': 'text/plain; charset=utf-8'}
    );
  });

  router.all('/files/<path|.*>', createStaticHandler('D:\\work\\doc'));

  final html = generateHtmlFileList(files_path);
  // File('index.html').writeAsStringSync(html);
  var handler = createDynamicHtmlHandler(html);
  
  // Start the server
  var server = await io.serve(handler, 'localhost', 8080);
  
  print('Server running on localhost:${server.port}');
}