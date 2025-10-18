// class SignInAnonymouslyFooter extends ConsumerWidget {
//   const SignInAnonymouslyFooter({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     return Column(
//       children: [
//         gapH8,
//         const Row(
//           children: [
//             Expanded(child: Divider()),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: Sizes.p8),
//               child: Text('or'),
//             ),
//             Expanded(child: Divider()),
//           ],
//         ),
//         TextButton(
//           onPressed: () => ref.read(firebaseAuthProvider).signInAnonymously(),
//           child: const Text('Sign in anonymously'),
//         ),
//       ],
//     );
//   }
// }