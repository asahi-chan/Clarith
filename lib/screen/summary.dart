import 'package:clarith/service/ai_service.dart';
import 'package:flutter/material.dart';

class SummaryPage extends StatefulWidget {
  final String summary;

  const SummaryPage({super.key, required this.summary});

  @override
  _SummaryPageState createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  @override
  Widget build(BuildContext context) {
    // 仮のスキルデータ（あとでFirestore等に差し替え前提）
    final skills = <SkillStat>[
      SkillStat(
        name: 'Reflection',
        level: 7,
        exp: 320,
        nextExp: 500,
        icon: Icons.auto_stories,
      ),
      SkillStat(
        name: 'Study',
        level: 5,
        exp: 210,
        nextExp: 400,
        icon: Icons.school,
      ),
      SkillStat(
        name: 'Health',
        level: 3,
        exp: 90,
        nextExp: 250,
        icon: Icons.favorite,
      ),
      SkillStat(
        name: 'Career',
        level: 2,
        exp: 40,
        nextExp: 200,
        icon: Icons.work,
      ),
      SkillStat(
        name: 'Communication',
        level: 4,
        exp: 160,
        nextExp: 300,
        icon: Icons.forum,
      ),
      SkillStat(
        name: 'Creativity',
        level: 6,
        exp: 260,
        nextExp: 450,
        icon: Icons.lightbulb,
      ),
    ];

    final overallLevel = _calcOverallLevel(skills);
    final overallProgress = _calcOverallProgress(skills);

    return Scaffold(
      appBar: AppBar(title: const Text('Skill Status')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ① 画面上部：要約（既存ロジック）
            Card(
              elevation: 0,
              child: SizedBox(
                height: 150, // ← 高さを固定（重要）
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: FutureBuilder<String>(
                    future: GeminiService().generateSummary(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return const Text('エラーが発生しました');
                      } else {
                        return SingleChildScrollView(
                          child: Text(
                            snapshot.data ?? '要約がありません',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ② ここから：空白部分に「スキルステータス(仮)」
            _OverallStatusCard(
              overallLevel: overallLevel,
              overallProgress: overallProgress,
              subtitle: '行動ログからスキルが成長します（仮）',
            ),

            const SizedBox(height: 12),

            // ③ スキル一覧（グリッド）
            Expanded(
              child: GridView.builder(
                itemCount: skills.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (context, i) {
                  final s = skills[i];
                  return _SkillCard(skill: s);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _calcOverallLevel(List<SkillStat> skills) {
    if (skills.isEmpty) return 1;
    final avg =
        skills.map((e) => e.level).reduce((a, b) => a + b) / skills.length;
    return avg.round().clamp(1, 99);
  }

  double _calcOverallProgress(List<SkillStat> skills) {
    if (skills.isEmpty) return 0.0;
    final ratios = skills
        .map((e) => e.nextExp == 0 ? 0.0 : (e.exp / e.nextExp))
        .toList();
    final avg = ratios.reduce((a, b) => a + b) / ratios.length;
    return avg.clamp(0.0, 1.0);
  }
}

class SkillStat {
  final String name;
  final int level;
  final int exp;
  final int nextExp;
  final IconData icon;

  SkillStat({
    required this.name,
    required this.level,
    required this.exp,
    required this.nextExp,
    required this.icon,
  });
}

class _OverallStatusCard extends StatelessWidget {
  final int overallLevel;
  final double overallProgress;
  final String subtitle;

  const _OverallStatusCard({
    required this.overallLevel,
    required this.overallProgress,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.stars),
                const SizedBox(width: 8),
                Text(
                  'Overall Level: Lv.$overallLevel',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                Text('${(overallProgress * 100).round()}%'),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: overallProgress),
            const SizedBox(height: 8),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  final SkillStat skill;

  const _SkillCard({required this.skill});

  @override
  Widget build(BuildContext context) {
    final progress = skill.nextExp == 0
        ? 0.0
        : (skill.exp / skill.nextExp).clamp(0.0, 1.0);

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(skill.icon),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    skill.name,
                    style: Theme.of(context).textTheme.titleSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Lv.${skill.level}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'EXP ${skill.exp}/${skill.nextExp}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: progress),
          ],
        ),
      ),
    );
  }
}
