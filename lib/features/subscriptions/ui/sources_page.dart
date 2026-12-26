// import 'package:material_ui/material_ui.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:raven/features/subscriptions/repository/providers.dart';
// import 'package:raven/features/subscriptions/ui/publisher_result.dart';
//
// class SourcesPage extends ConsumerStatefulWidget {
//   const SourcesPage({super.key});
//
//   @override
//   ConsumerState<SourcesPage> createState() => _SourcesPageState();
// }
//
// class _SourcesPageState extends ConsumerState<SourcesPage> {
//   final TextEditingController _controller = TextEditingController();
//   final List<String> _submittedUrls = [];
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   void _submit() {
//     final urls = _controller.text
//         .split('\n')
//         .map((url) => url.trim())
//         .where((url) => url.isNotEmpty)
//         .toList();
//     if (urls.isEmpty) return;
//
//     for (final url in urls) {
//       ref.invalidate(savePublisherProvider(url: url));
//     }
//
//     setState(() {
//       _submittedUrls.addAll(urls);
//       _controller.clear();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Add Sources")),
//       body: Column(
//         children: [
//           Expanded(
//             child: ListView.builder(
//               padding: const EdgeInsets.all(16),
//               itemCount: _submittedUrls.length,
//               itemBuilder: (context, index) {
//                 final url = _submittedUrls[index];
//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     PublisherResult(url: url),
//                     const SizedBox(height: 16),
//                   ],
//                 );
//               },
//             ),
//           ),
//           SafeArea(
//             top: false,
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.end,
//                 children: [
//                   Expanded(
//                     child: TextField(
//                       controller: _controller,
//                       minLines: 1,
//                       maxLines: 5,
//                       keyboardType: TextInputType.multiline,
//                       decoration: InputDecoration(
//                         hintText: "Enter source URLs, one per line",
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(24),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 18,
//                           vertical: 12,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Consumer(
//                     builder: (context, ref, child) {
//                       final isLoading = _submittedUrls.any(
//                         (url) => ref
//                             .watch(savePublisherProvider(url: url))
//                             .isLoading,
//                       );
//                       return IconButton.filled(
//                         onPressed: isLoading ? null : _submit,
//                         icon: isLoading
//                             ? const SizedBox(
//                                 width: 24,
//                                 height: 24,
//                                 child: CircularProgressIndicator(
//                                   strokeWidth: 2,
//                                 ),
//                               )
//                             : const Icon(Icons.send_rounded),
//                         tooltip: "Fetch source",
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
