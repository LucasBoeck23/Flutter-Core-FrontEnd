import 'dart:io';
import 'dart:convert';

void main(List<String> args) {
  final String lcovPath = args.isNotEmpty ? args[0] : 'coverage/lcov.info';
  final String outDir = args.length > 1 ? args[1] : 'coverage/html';

  final File lcov = File(lcovPath);
  if (!lcov.existsSync()) {
    stderr.writeln('lcov.info não encontrado em $lcovPath');
    stderr.writeln('Rode antes: flutter test --coverage --no-pub');
    exit(2);
  }

  final List<_FileCoverage> files = _parseLcov(lcov.readAsStringSync());
  files.sort((a, b) => a.path.compareTo(b.path));

  Directory(outDir).createSync(recursive: true);
  _writeIndex(files, outDir);
  for (final _FileCoverage f in files) {
    _writeFile(f, outDir);
  }

  final int totalHit = files.fold(0, (s, f) => s + f.hit);
  final int totalLines = files.fold(0, (s, f) => s + f.total);
  final double pct = totalLines == 0 ? 0 : (totalHit / totalLines) * 100;
  stdout.writeln(
    'Cobertura: ${pct.toStringAsFixed(1)}%  ($totalHit/$totalLines linhas)',
  );
  stdout.writeln('Relatório: ${File('$outDir/index.html').absolute.path}');
}

class _FileCoverage {
  _FileCoverage(this.path);
  final String path;
  final Map<int, int> lineHits = <int, int>{};

  int get hit => lineHits.values.where((int v) => v > 0).length;
  int get total => lineHits.length;
  double get pct => total == 0 ? 0 : (hit / total) * 100;
  String get safeName =>
      path.replaceAll(RegExp(r'[\\/:.]+'), '_').replaceAll('__', '_');
}

List<_FileCoverage> _parseLcov(String src) {
  final List<_FileCoverage> result = <_FileCoverage>[];
  _FileCoverage? current;
  for (final String line in const LineSplitter().convert(src)) {
    if (line.startsWith('SF:')) {
      current = _FileCoverage(_normalizePath(line.substring(3)));
    } else if (line.startsWith('DA:') && current != null) {
      final List<String> parts = line.substring(3).split(',');
      if (parts.length >= 2) {
        final int? lineNo = int.tryParse(parts[0]);
        final int? hits = int.tryParse(parts[1]);
        if (lineNo != null && hits != null) {
          current.lineHits[lineNo] = hits;
        }
      }
    } else if (line == 'end_of_record' && current != null) {
      result.add(current);
      current = null;
    }
  }
  return result;
}

String _normalizePath(String raw) {
  final String normalized = raw.replaceAll('\\', '/');
  final int idx = normalized.indexOf('lib/');
  return idx >= 0 ? normalized.substring(idx) : normalized;
}

String _colorFor(double pct) {
  if (pct >= 90) return '#1f8a3a';
  if (pct >= 75) return '#5fb14b';
  if (pct >= 50) return '#d4a017';
  if (pct >= 25) return '#e07b00';
  return '#c0392b';
}

void _writeIndex(List<_FileCoverage> files, String outDir) {
  final int totalHit = files.fold(0, (s, f) => s + f.hit);
  final int totalLines = files.fold(0, (s, f) => s + f.total);
  final double pct = totalLines == 0 ? 0 : (totalHit / totalLines) * 100;

  final StringBuffer sb = StringBuffer();
  sb.writeln('<!doctype html><html lang="pt-BR"><head>');
  sb.writeln('<meta charset="utf-8"><title>Cobertura — core_frontend</title>');
  sb.writeln('<style>$_indexCss</style></head><body>');
  sb.writeln('<header>');
  sb.writeln('<h1>Cobertura de testes</h1>');
  sb.writeln(
    '<div class="summary"><span class="pct" style="background:${_colorFor(pct)}">'
    '${pct.toStringAsFixed(1)}%</span>'
    '<span class="meta">$totalHit linhas executadas de $totalLines '
    '(${files.length} arquivos)</span></div>',
  );
  sb.writeln('</header>');

  sb.writeln('<table>');
  sb.writeln(
    '<thead><tr><th>Arquivo</th><th>Cobertura</th><th class="num">Hit</th>'
    '<th class="num">Total</th></tr></thead><tbody>',
  );
  final List<_FileCoverage> sorted = <_FileCoverage>[...files]
    ..sort((a, b) => a.pct.compareTo(b.pct));
  for (final _FileCoverage f in sorted) {
    final String color = _colorFor(f.pct);
    final int barWidth = f.pct.round().clamp(1, 100);
    sb.writeln('<tr>');
    sb.writeln(
      '<td><a href="${f.safeName}.html">${_escape(f.path)}</a></td>',
    );
    sb.writeln(
      '<td><div class="bar"><span style="width:$barWidth%;background:$color"></span>'
      '<em>${f.pct.toStringAsFixed(1)}%</em></div></td>',
    );
    sb.writeln('<td class="num">${f.hit}</td>');
    sb.writeln('<td class="num">${f.total}</td>');
    sb.writeln('</tr>');
  }
  sb.writeln('</tbody></table></body></html>');

  File('$outDir/index.html').writeAsStringSync(sb.toString());
}

void _writeFile(_FileCoverage f, String outDir) {
  final File source = File(f.path);
  final List<String> lines = source.existsSync()
      ? source.readAsLinesSync()
      : <String>[];

  final StringBuffer sb = StringBuffer();
  sb.writeln('<!doctype html><html lang="pt-BR"><head>');
  sb.writeln('<meta charset="utf-8"><title>${_escape(f.path)}</title>');
  sb.writeln('<style>$_fileCss</style></head><body>');
  sb.writeln('<header>');
  sb.writeln('<a href="index.html" class="back">← voltar</a>');
  sb.writeln('<h1>${_escape(f.path)}</h1>');
  sb.writeln(
    '<div class="summary"><span class="pct" style="background:${_colorFor(f.pct)}">'
    '${f.pct.toStringAsFixed(1)}%</span>'
    '<span class="meta">${f.hit}/${f.total} linhas</span></div>',
  );
  sb.writeln('</header>');

  sb.writeln('<table class="src"><tbody>');
  for (int i = 0; i < lines.length; i++) {
    final int lineNo = i + 1;
    final int? hits = f.lineHits[lineNo];
    final String cls = hits == null
        ? 'idle'
        : hits == 0
            ? 'miss'
            : 'hit';
    final String hitText = hits == null ? '' : '$hits';
    sb.writeln(
      '<tr class="$cls">'
      '<td class="ln">$lineNo</td>'
      '<td class="hits">$hitText</td>'
      '<td class="code"><pre>${_escape(lines[i])}</pre></td>'
      '</tr>',
    );
  }
  sb.writeln('</tbody></table></body></html>');

  File('$outDir/${f.safeName}.html').writeAsStringSync(sb.toString());
}

String _escape(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

const String _indexCss = r'''
* { box-sizing: border-box; }
body { font: 14px -apple-system, BlinkMacSystemFont, "Segoe UI", system-ui, sans-serif;
  margin: 0; padding: 0; background: #fafafa; color: #222; }
header { padding: 24px 32px; background: #fff; border-bottom: 1px solid #ddd; }
h1 { margin: 0 0 12px; font-size: 22px; font-weight: 600; }
.summary { display: flex; align-items: center; gap: 12px; }
.pct { color: #fff; font-weight: 700; padding: 6px 14px; border-radius: 4px;
  font-size: 16px; min-width: 70px; text-align: center; }
.meta { color: #666; }
table { border-collapse: collapse; width: calc(100% - 64px); margin: 24px 32px; background: #fff;
  border: 1px solid #ddd; border-radius: 4px; }
th, td { padding: 10px 14px; text-align: left; border-bottom: 1px solid #eee; }
th { background: #f5f5f5; font-weight: 600; font-size: 12px; text-transform: uppercase;
  letter-spacing: 0.5px; color: #555; }
tr:last-child td { border-bottom: none; }
tr:hover { background: #fafafa; }
td a { color: #0b5fff; text-decoration: none; font-family: ui-monospace, monospace; font-size: 13px; }
td a:hover { text-decoration: underline; }
.num { text-align: right; font-variant-numeric: tabular-nums; color: #666; width: 80px; }
.bar { position: relative; background: #eee; border-radius: 2px; height: 18px; min-width: 220px; }
.bar span { display: block; height: 100%; border-radius: 2px; transition: none; }
.bar em { position: absolute; top: 0; left: 8px; right: 8px; line-height: 18px;
  font-style: normal; font-weight: 600; font-size: 12px; color: #fff;
  text-shadow: 0 0 2px rgba(0,0,0,0.4); font-variant-numeric: tabular-nums; }
''';

const String _fileCss = r'''
* { box-sizing: border-box; }
body { font: 13px ui-monospace, "SF Mono", Menlo, Consolas, monospace;
  margin: 0; padding: 0; background: #fafafa; color: #222; }
header { padding: 20px 32px; background: #fff; border-bottom: 1px solid #ddd; }
h1 { margin: 8px 0 12px; font-size: 16px; font-weight: 600; word-break: break-all; }
.back { display: inline-block; color: #0b5fff; text-decoration: none; font-size: 13px; }
.back:hover { text-decoration: underline; }
.summary { display: flex; align-items: center; gap: 12px; }
.pct { color: #fff; font-weight: 700; padding: 4px 10px; border-radius: 3px;
  font-size: 13px; }
.meta { color: #666; font-size: 12px; }
table.src { border-collapse: collapse; width: 100%; }
table.src tr { vertical-align: top; }
table.src td { padding: 0; border: 0; }
.ln { width: 56px; padding: 0 12px 0 24px; text-align: right;
  color: #888; font-size: 12px; user-select: none;
  border-right: 1px solid #e0e0e0; }
.hits { width: 56px; padding: 0 12px; text-align: right;
  color: #999; font-size: 11px; user-select: none;
  border-right: 1px solid #e0e0e0; }
.code pre { margin: 0; padding: 0 16px; font: inherit; white-space: pre;
  overflow-x: auto; }
tr.hit  .ln, tr.hit  .hits { background: #e6f4ea; color: #1f8a3a; }
tr.hit  .code { background: #f4faf6; }
tr.miss .ln, tr.miss .hits { background: #fde7e9; color: #c0392b; font-weight: 600; }
tr.miss .code { background: #fdf3f4; }
tr.idle .code, tr.idle .ln, tr.idle .hits { background: #fff; }
''';
