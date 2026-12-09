import 'cursus_user_dto.dart';
import 'project_user_dto.dart';
import 'skill_dto.dart';
import 'user_dto.dart';

extension SkillDtoRules on SkillDto {
  int get wholeLevel => level.floor();

  int get percentage => ((level - level.floor()) * 100).round(); // 7.42 → 42
}

extension UserDtoRules on UserDto {
  /// Le cursus affiché à l'ouverture du profil :
  /// ① parmi les cursus `main`, le plus récent ;
  /// ② s'il n'y en a aucun, le plus récent tous cursus confondus ;
  /// ③ `null` si l'étudiant n'a aucun cursus.
  CursusUserDto? get defaultCursus =>
      _latest(cursusUsers.where((c) => c.cursus.kind == 'main')) ??
      _latest(cursusUsers);

  /// Le cursus commencé le plus récemment (`beginAt` absent = le plus ancien).
  CursusUserDto? _latest(Iterable<CursusUserDto> cursus) {
    if (cursus.isEmpty) {
      return null;
    }
    return cursus.reduce((latest, c) {
      final latestStart = latest.beginAt;
      final start = c.beginAt;
      if (start == null) {
        return latest;
      }
      if (latestStart == null || start.isAfter(latestStart)) {
        return c;
      }
      return latest;
    });
  }

  List<ProjectUserDto> get displayedProjects {
    int _cursusRank(ProjectUserDto p, int? mainCursusId) =>
        p.cursusIds.contains(mainCursusId) ? 0 : 1;

    int _successRank(ProjectUserDto p) => p.validated == true ? 0 : 1;

    final mainCursusId = defaultCursus?.cursus.id;

    final projects = projectsUsers.where((p) => p.validated != null).toList();

    projects.sort((a, b) {
      // ① le cursus : ceux du cursus principal d'abord
      final byCursus = _cursusRank(
        a,
        mainCursusId,
      ).compareTo(_cursusRank(b, mainCursusId));
      if (byCursus != 0) return byCursus;

      // ② la réussite : les réussis d'abord
      final bySuccess = _successRank(a).compareTo(_successRank(b));
      if (bySuccess != 0) return bySuccess;

      // ③ l'ordre alphabétique, sans tenir compte des majuscules
      return a.project.name.toLowerCase().compareTo(
        b.project.name.toLowerCase(),
      );
    });

    return projects;
  }
}
