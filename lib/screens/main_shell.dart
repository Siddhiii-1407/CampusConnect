import 'package:material_ui/material_ui.dart';

import '../models/item_report.dart';
import '../models/student_profile.dart';
import '../services/auth_service.dart';
import '../services/report_service.dart';
import '../utils/report_formatters.dart';
import '../widgets/report_card.dart';
import 'report_form_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  String _browseQuery = '';
  StudentSession? _loadedProfile;
  late Stream<List<ItemReport>> _reportsStream;
  StudentSession? get _user => _loadedProfile ?? AuthService.currentUser;

  @override
  void initState() {
    super.initState();
    _reportsStream = ReportService.watchReports();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await AuthService.loadProfile();
    if (mounted && profile != null) {
      setState(() => _loadedProfile = profile);
    }
  }

  Future<void> _openForm(String type,
      {ItemReport? report, required String studentName}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ReportFormScreen(
          type: type,
          report: report,
          studentName: studentName,
        ),
      ),
    );
  }

  Future<void> _deleteReport(ItemReport report) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete report?'),
        content: const Text(
            'This will permanently remove the report and its photo.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ReportService.deleteReport(report);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Report deleted.')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete report: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return StreamBuilder<List<ItemReport>>(
      stream: _reportsStream,
      builder: (context, reportsSnapshot) {
        if (reportsSnapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 44),
                    const SizedBox(height: 12),
                    const Text('Reports could not be loaded',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('${reportsSnapshot.error}',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => setState(() {
                        _reportsStream = ReportService.watchReports();
                      }),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        if (!reportsSnapshot.hasData) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final reports = reportsSnapshot.data!;
        final profile = StudentProfile(
          name: user.name,
          email: user.email,
          college: user.college,
        );
        final myReports =
            reports.where((report) => report.ownerId == user.uid).toList();
        final pages = [
          _HomeTab(
            reports: reports,
            profile: profile,
            onCreate: (type) => _openForm(type, studentName: profile.name),
            onSearch: (query) => setState(() {
              _browseQuery = query;
              _tab = 1;
            }),
            onBrowse: () => setState(() => _tab = 1),
            onDetails: _showDetails,
          ),
          _BrowseTab(
            reports: reports,
            initialQuery: _browseQuery,
            onDetails: _showDetails,
          ),
          _MyReportsTab(
            reports: myReports,
            onDetails: _showDetails,
            onEdit: (report) =>
                _openForm(report.type, report: report, studentName: profile.name),
            onDelete: _deleteReport,
          ),
          _ProfileTab(
            profile: profile,
            onSave: _saveProfile,
            onLogout: _logout,
          ),
        ];
        return Scaffold(
          body: SafeArea(
            child: IndexedStack(index: _tab, children: pages),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (index) => setState(() => _tab = index),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home'),
              NavigationDestination(
                  icon: Icon(Icons.search_rounded), label: 'Browse'),
              NavigationDestination(
                  icon: Icon(Icons.assignment_outlined),
                  selectedIcon: Icon(Icons.assignment_rounded),
                  label: 'My reports'),
              NavigationDestination(
                  icon: Icon(Icons.person_outline), label: 'Profile'),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveProfile(
      String name, String college, BuildContext pageContext) async {
    try {
      final updated =
          await AuthService.updateProfile(name: name, college: college);
      if (mounted) {
        setState(() => _loadedProfile = updated);
      }
      if (pageContext.mounted) {
        ScaffoldMessenger.of(pageContext)
            .showSnackBar(const SnackBar(content: Text('Profile updated.')));
      }
    } catch (error) {
      if (pageContext.mounted) {
        ScaffoldMessenger.of(pageContext).showSnackBar(
          SnackBar(content: Text('Could not update profile: $error')),
        );
      }
    }
  }

  Future<void> _logout(BuildContext pageContext) async {
    try {
      await AuthService.signOut();
    } catch (error) {
      if (pageContext.mounted) {
        ScaffoldMessenger.of(pageContext).showSnackBar(
          SnackBar(content: Text('Could not sign out: $error')),
        );
      }
    }
  }

  void _showDetails(ItemReport report) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (report.imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    report.imageUrl!,
                    height: 210,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              const SizedBox(height: 14),
              Text(report.title,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                  '${report.type}  ·  ${report.category}  ·  ${report.location}',
                  style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 14),
              if (report.description.isNotEmpty) ...[
                const Text('Description',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(report.description),
                const SizedBox(height: 14),
              ],
              Text('Reported by ${report.ownerName}'),
              Text(
                  'Date: ${formatReportDate(report.date)}'),
              const SizedBox(height: 14),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.contact_mail_outlined),
                title: const Text('Contact'),
                subtitle: Text(report.contact),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final List<ItemReport> reports;
  final StudentProfile profile;
  final ValueChanged<String> onCreate;
  final ValueChanged<String> onSearch;
  final VoidCallback onBrowse;
  final ValueChanged<ItemReport> onDetails;

  const _HomeTab({
    required this.reports,
    required this.profile,
    required this.onCreate,
    required this.onSearch,
    required this.onBrowse,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    final lost = reports.where((report) => report.type == 'Lost').length;
    final found = reports.where((report) => report.type == 'Found').length;
    final recent = reports.take(4).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Row(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                  color: const Color(0xFFE5EDFF),
                  borderRadius: BorderRadius.circular(15)),
              child: const Icon(Icons.school_rounded,
                  color: Color(0xFF173B75), size: 27),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CampusConnect',
                      style:
                          TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  Text('Hi, ${profile.name}',
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 12)),
                ],
              ),
            ),
            const CircleAvatar(
              backgroundColor: Color(0xFFE5EDFF),
              child: Icon(Icons.person_outline, color: Color(0xFF173B75)),
            ),
          ],
        ),
        const SizedBox(height: 17),
        TextField(
          textInputAction: TextInputAction.search,
          onSubmitted: onSearch,
          decoration: InputDecoration(
            hintText: 'Search lost and found items',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              tooltip: 'Browse all reports',
              onPressed: onBrowse,
              icon: const Icon(Icons.arrow_forward),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF173B75), Color(0xFF527BC4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(23),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('A little help goes a long way',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 7),
              const Text(
                  'Report a lost item or help return something to its owner.',
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              const SizedBox(height: 17),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: () => onCreate('Lost'),
                    style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF173B75)),
                    icon: const Icon(Icons.search),
                    label: const Text('Report lost'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => onCreate('Found'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                    icon: const Icon(Icons.volunteer_activism_outlined),
                    label: const Text('Report found'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text('Campus overview',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _StatCard(
                    title: 'Lost items',
                    count: lost,
                    icon: Icons.search,
                    tint: const Color(0xFFFFF1E0))),
            const SizedBox(width: 10),
            Expanded(
                child: _StatCard(
                    title: 'Found items',
                    count: found,
                    icon: Icons.check_circle_outline,
                    tint: const Color(0xFFE7F6EE))),
            const SizedBox(width: 10),
            Expanded(
                child: _StatCard(
                    title: 'Total reports',
                    count: reports.length,
                    icon: Icons.list_alt,
                    tint: const Color(0xFFE5EDFF))),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
                child: Text('Recent reports',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            TextButton(onPressed: onBrowse, child: const Text('See all')),
          ],
        ),
        if (recent.isEmpty)
          const _EmptyState(
              icon: Icons.inbox_outlined,
              title: 'No reports yet',
              message: 'New campus lost and found reports will appear here.')
        else
          ...recent.map((report) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child:
                    ReportCard(report: report, onTap: () => onDetails(report)),
              )),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color tint;

  const _StatCard(
      {required this.title,
      required this.count,
      required this.icon,
      required this.tint});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(17)),
      child: Column(
        children: [
          CircleAvatar(
              radius: 17,
              backgroundColor: tint,
              child: Icon(icon, size: 18, color: const Color(0xFF3157A4))),
          const SizedBox(height: 8),
          Text('$count',
              style:
                  const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: Colors.black54)),
        ],
      ),
    );
  }
}

class _BrowseTab extends StatefulWidget {
  final List<ItemReport> reports;
  final String initialQuery;
  final ValueChanged<ItemReport> onDetails;

  const _BrowseTab({
    required this.reports,
    required this.initialQuery,
    required this.onDetails,
  });

  @override
  State<_BrowseTab> createState() => _BrowseTabState();
}

class _BrowseTabState extends State<_BrowseTab> {
  final _search = TextEditingController();
  String _type = 'All';
  String _category = 'All';
  static const _categories = [
    'All',
    'ID Card',
    'Wallet',
    'Books',
    'Mobile',
    'Keys',
    'Bottle',
    'Bag',
    'Clothing',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    _search.text = widget.initialQuery;
  }

  @override
  void didUpdateWidget(covariant _BrowseTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuery != widget.initialQuery) {
      _search.text = widget.initialQuery;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final filtered = widget.reports.where((report) {
      final matchesText = [
        report.title,
        report.category,
        report.location,
        report.description
      ].any((value) => value.toLowerCase().contains(query));
      return matchesText &&
          (_type == 'All' || report.type == _type) &&
          (_category == 'All' || report.category == _category);
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        const Text('Browse items',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        const Text('Search reports posted by your campus community.',
            style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 17),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
              hintText: 'Search name, category or location',
              prefixIcon: Icon(Icons.search)),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          children: ['All', 'Lost', 'Found']
              .map((type) => ChoiceChip(
                    label: Text(type),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ))
              .toList(),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          initialValue: _category,
          decoration: const InputDecoration(
              labelText: 'Category', prefixIcon: Icon(Icons.tune)),
          items: _categories
              .map((category) =>
                  DropdownMenuItem(value: category, child: Text(category)))
              .toList(),
          onChanged: (value) => setState(() => _category = value ?? 'All'),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          const _EmptyState(
              icon: Icons.search_off,
              title: 'No matching reports',
              message: 'Try another search or adjust the filters.')
        else
          ...filtered.map((report) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ReportCard(
                    report: report, onTap: () => widget.onDetails(report)),
              )),
      ],
    );
  }
}

class _MyReportsTab extends StatelessWidget {
  final List<ItemReport> reports;
  final ValueChanged<ItemReport> onDetails;
  final ValueChanged<ItemReport> onEdit;
  final ValueChanged<ItemReport> onDelete;

  const _MyReportsTab({
    required this.reports,
    required this.onDetails,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        const Text('My reports',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        const Text('Edit or remove reports you have shared.',
            style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 16),
        if (reports.isEmpty)
          const _EmptyState(
              icon: Icons.assignment_outlined,
              title: 'You have no reports',
              message: 'Use the Home tab to publish your first item report.')
        else
          ...reports.map(
            (report) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ReportCard(
                report: report,
                onTap: () => onDetails(report),
                trailing: PopupMenuButton<String>(
                  tooltip: 'Report actions',
                  onSelected: (value) =>
                      value == 'edit' ? onEdit(report) : onDelete(report),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                        value: 'edit',
                        child: ListTile(
                            leading: Icon(Icons.edit_outlined),
                            title: Text('Edit'))),
                    PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                            leading: Icon(Icons.delete_outline),
                            title: Text('Delete'))),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProfileTab extends StatefulWidget {
  final StudentProfile profile;
  final Future<void> Function(String, String, BuildContext) onSave;
  final Future<void> Function(BuildContext) onLogout;

  const _ProfileTab(
      {required this.profile, required this.onSave, required this.onLogout});

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  late final _name = TextEditingController(text: widget.profile.name);
  late final _college = TextEditingController(text: widget.profile.college);
  bool _saving = false;

  @override
  void didUpdateWidget(covariant _ProfileTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile.name != widget.profile.name) {
      _name.text = widget.profile.name;
    }
    if (oldWidget.profile.college != widget.profile.college) {
      _college.text = widget.profile.college;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _college.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        const Text('Profile',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 18),
        Center(
          child: CircleAvatar(
            radius: 38,
            backgroundColor: const Color(0xFFE5EDFF),
            child: Text(
              widget.profile.name.isEmpty
                  ? 'S'
                  : widget.profile.name.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                  color: Color(0xFF173B75),
                  fontWeight: FontWeight.bold,
                  fontSize: 28),
            ),
          ),
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
              labelText: 'Student name',
              prefixIcon: Icon(Icons.person_outline)),
        ),
        const SizedBox(height: 13),
        TextFormField(
          initialValue: widget.profile.email,
          readOnly: true,
          decoration: const InputDecoration(
              labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
        ),
        const SizedBox(height: 13),
        TextField(
          controller: _college,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
              labelText: 'College name',
              prefixIcon: Icon(Icons.account_balance_outlined)),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _saving
              ? null
              : () async {
                  if (_name.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Student name is required.')));
                    return;
                  }
                  setState(() => _saving = true);
                  try {
                    await widget.onSave(_name.text, _college.text, context);
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          icon: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          label: const Text('Save profile'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => widget.onLogout(context),
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _EmptyState(
      {required this.icon, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          Icon(icon, size: 38, color: const Color(0xFF8292B2)),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 12)),
        ],
      ),
    );
  }
}
