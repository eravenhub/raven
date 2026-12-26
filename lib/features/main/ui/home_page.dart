import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/groups/repository/groups_provider.dart';
import 'package:raven/features/search/ui/search_delegate.dart';
import 'package:raven/routing/router.dart';

class HomePage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeGroup = ref.watch(activeGroupProvider);
    final drawerWidgets = <Widget>[];
    for (final route in routes.skip(2)) {
      drawerWidgets.add(
        Padding(
          padding: AppInsets.drawerItem,
          child: ListTile(
            leading: Icon(route.icon),
            title: Text(route.title),
            onTap: () {
              context.push(route.path);
              Navigator.pop(context);
            },
          ),
        ),
      );
    }

    return Scaffold(
      drawerEdgeDragWidth: MediaQuery.of(context).size.width / 4,
      appBar: AppBar(
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        title: Text(activeGroup?.name ?? 'Home'),
        actions: [
          IconButton(
            onPressed: () {
              showSearch(context: context, delegate: CustomSearchDelegate());
            },
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: Center(child: routes[1].page),
      drawer: Drawer(
        child: ListView(
          physics: BouncingScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              child: Text(
                DateFormat("EEEE\nMMMM d").format(ref.read(dateProvider)),
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
            ...drawerWidgets,
          ],
        ),
      ),
    );
  }
}
