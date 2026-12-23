import 'package:flutter/widgets.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'page_frame.dart';

class ContentPage extends StatefulWidget {
  const ContentPage({super.key});

  @override
  State<ContentPage> createState() => _ContentPageState();
}

class _ContentPageState extends State<ContentPage> {
  int _tab = 0;
  int _tile = 0;

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      title: 'Content',
      subtitle: 'Tabs, lists, tables, tags and identity.',
      children: [
        Section(
          title: 'Tabs',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SuTabs(
                tabs: const ['Details', 'History', 'Sharing'],
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
              Padding(
                padding: const EdgeInsets.only(top: SuSpace.s3),
                child: Text('Tab ${_tab + 1} content'),
              ),
            ],
          ),
        ),
        Section(
          title: 'List',
          child: Column(
            children: [
              for (var i = 0; i < 3; i++)
                SuListTile(
                  title: ['GitHub', 'AWS root', 'Stripe'][i],
                  subtitle: ['2 days ago', 'Expires in 5 days', 'Today'][i],
                  leading: SuAvatar(name: ['GitHub', 'AWS root', 'Stripe'][i]),
                  trailing: const Icon(LucideIcons.chevronRight, size: 18),
                  selected: _tile == i,
                  onTap: () => setState(() => _tile = i),
                ),
            ],
          ),
        ),
        const Section(
          title: 'Tags and badges',
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SuTag(label: 'Neutral'),
              SuTag(label: 'Active', status: SuStatus.success),
              SuTag(label: 'Expiring', status: SuStatus.warning),
              SuTag(label: 'Expired', status: SuStatus.error),
              SizedBox(width: SuSpace.s4),
              SuBadge(count: 3, child: Icon(LucideIcons.bell, size: 24)),
              SizedBox(width: SuSpace.s5),
              SuBadge(count: 120, child: Icon(LucideIcons.mail, size: 24)),
            ],
          ),
        ),
        const Section(
          title: 'Accordion',
          child: Column(
            children: [
              SuAccordion(
                title: 'What is an accent?',
                initiallyExpanded: true,
                child: Text('A single colour for actions, links and focus.'),
              ),
              SuAccordion(
                title: 'Can I change it later?',
                child: Text('Yes, anytime from Appearance.'),
              ),
            ],
          ),
        ),
        const Section(
          title: 'Data table',
          child: SuDataTable(
            columns: ['Name', 'Rotates', 'Status'],
            rows: [
              ['GitHub', '90 days', 'Healthy'],
              ['AWS root', '30 days', 'Expiring'],
              ['Stripe', '60 days', 'Healthy'],
            ],
          ),
        ),
      ],
    );
  }
}
