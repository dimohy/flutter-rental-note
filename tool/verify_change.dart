import 'dart:io';

Future<void> main(List<String> arguments) async {
  if (arguments.length != 1 ||
      !['chapter1', 'capstone'].contains(arguments.single)) {
    stderr.writeln('사용법: dart run tool/verify_change.dart chapter1|capstone');
    exitCode = 64;
    return;
  }

  final workspace = File('pubspec.yaml');
  if (!workspace.existsSync() || !File('PRD.md').existsSync()) {
    stderr.writeln('대여 노트 프로젝트 루트에서 실행하세요.');
    exitCode = 2;
    return;
  }

  final chapter = arguments.single;
  final flutter = Platform.isWindows ? 'flutter.bat' : 'flutter';
  final checks = <(String, String, List<String>)>[
    (
      '바뀐 Dart 파일 형식',
      Platform.resolvedExecutable,
      [
        'format',
        '--output=none',
        '--set-exit-if-changed',
        'lib',
        'test',
        'tool',
      ],
    ),
    ('정적 분석', Platform.resolvedExecutable, ['analyze', '--fatal-infos']),
    (
      '1장 저장 실패와 정상 반납',
      flutter,
      ['test', '--reporter', 'expanded', 'test/widget_test.dart'],
    ),
    if (chapter == 'capstone')
      (
        '15장 오프라인 대기, 응답 유실, 같은 ID와 중복 방지',
        flutter,
        ['test', '--reporter', 'expanded', 'test/return_queue_test.dart'],
      ),
  ];

  for (final (label, executable, args) in checks) {
    stdout.writeln('\n[검사] $label');
    final process = await Process.start(
      executable,
      args,
      runInShell: Platform.isWindows && executable == flutter,
    );
    await Future.wait([
      stdout.addStream(process.stdout),
      stderr.addStream(process.stderr),
    ]);
    final result = await process.exitCode;
    if (result != 0) {
      stderr.writeln('[실패] $label (종료 코드 $result)');
      exitCode = result;
      return;
    }
    stdout.writeln('[통과] $label');
  }
  stdout.writeln('\n직접 보지 않은 기기 화면과 실제 HTTP 서버 결과는 실습 기록에서 따로 표시하세요.');
}
