import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';


class FirstAidScreen extends StatefulWidget {
  const FirstAidScreen({super.key});

  @override
  State<FirstAidScreen> createState() => _FirstAidScreenState();
}

class _FirstAidScreenState extends State<FirstAidScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildSearchBar(),
                  const SizedBox(height: 30),
                  _buildEmergencyCall(),
                  const SizedBox(height: 30),
                  _buildCategoryGrid(),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      floating: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.white)),
      title: Text((getTranslated('firstAidGuide', context) ?? 'firstAidGuide'), style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.redAccent)),
    );
  }

  Widget _buildSearchBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(15)),
      child: TextField(
        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        decoration: InputDecoration(
          icon: Icon(Icons.search, color: isDark ? Colors.white38 : Colors.black38),
          hintText: (getTranslated('searchInstruction', context) ?? 'searchInstruction'),
          hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.black38),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildEmergencyCall() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.emergency, color: Colors.redAccent, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text((getTranslated('callAmbulance', context) ?? 'callAmbulance'), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                Text('112', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 18, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          const CircleAvatar(backgroundColor: Colors.redAccent, child: Icon(Icons.call, color: Colors.white)),
        ],
      ),
    );
  }

  /// What to do, step by step; [kind] is the key the category is named under, for its name is another word in every language.
  List<String> _getInstructions(String kind, BuildContext context) => [
        for (int step = 1; step <= 4; step++)
          getTranslated('first_aid_${kind}_$step', context)!,
      ];

  Widget _buildCategoryGrid() {
    final categories = [
      {'kind': 'burns', 'name': getTranslated('burns', context)!, 'icon': Icons.fire_hydrant_alt},
      {'kind': 'choking', 'name': getTranslated('choking', context)!, 'icon': Icons.air},
      {'kind': 'bleeding', 'name': getTranslated('bleeding', context)!, 'icon': Icons.bloodtype},
      {'kind': 'fractures', 'name': getTranslated('fractures', context)!, 'icon': Icons.healing},
      {'kind': 'fainting', 'name': getTranslated('fainting', context)!, 'icon': Icons.person_off},
      {'kind': 'poisoning', 'name': getTranslated('poisoning', context)!, 'icon': Icons.warning},
      {'kind': 'cpr', 'name': getTranslated('cpr', context)!, 'icon': Icons.favorite},
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 15, crossAxisSpacing: 15, childAspectRatio: 0.95),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final name = category['name'] as String;
        final icon = category['icon'] as IconData;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return InkWell(
          onTap: () {
            final steps = _getInstructions(category['kind'] as String, context);
            showModalBottomSheet(
              context: context,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
              isScrollControlled: true,
              builder: (context) => DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.55,
                maxChildSize: 0.8,
                minChildSize: 0.4,
                builder: (context, scrollController) => Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(10))),
                      const SizedBox(height: 20),
                      Icon(icon, size: 60, color: Colors.redAccent),
                      const SizedBox(height: 15),
                      Text(name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                      const SizedBox(height: 25),
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          itemCount: steps.length,
                          itemBuilder: (context, i) => Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
                                  child: Text('${i + 1}', style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Text(
                                    steps[i],
                                    style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, height: 1.5, fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                          icon: const Icon(Icons.check, color: Colors.white),
                          label: Text(getTranslated('health_understood', context)!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.redAccent.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.redAccent.withValues(alpha: 0.2)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.redAccent, size: 30),
                const SizedBox(height: 8),
                Text(name, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        );
      },
    ).animate().fadeIn();
  }
}
