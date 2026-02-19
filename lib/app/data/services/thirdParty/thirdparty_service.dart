import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';


GoogleSignIn googleSignIn = GoogleSignIn();
final FirebaseAuth _auth = FirebaseAuth.instance;

Future<User?> signInWithGoogle() async {
  try {
    final GoogleSignInAccount? googleSignInAccount = await googleSignIn.signIn();
    final GoogleSignInAuthentication googleSignInAuthentication =
        await googleSignInAccount!.authentication;
    print(googleSignInAuthentication.idToken);
    print("googleSignInAuthentication.idToken");
    final AuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleSignInAuthentication.accessToken,
      idToken: googleSignInAuthentication.idToken,
    );
    // isLoading.value = true;
    print(googleSignInAuthentication.accessToken);
    print("accessToken");
    final UserCredential authResult =
        await _auth.signInWithCredential(credential);
    final User? user = authResult.user;
    if (user != null) {
      assert(user.email != null);
      assert(user.displayName != null);
      assert(user.photoURL != null);
      assert(user.uid.isEmpty || user.uid != 'null');
      assert(user.uid.isEmpty || user.uid != 'null');
      assert(!user.isAnonymous);
      assert(await user.getIdToken() != 'null');
      final User? currentUser = _auth.currentUser;
      assert(user.uid == currentUser!.uid);
      print('sign In With Google succeeded: $user');
      // isLoading.value = true;
    }
    return user!;
  } on Exception catch (e) {
    print("gjldjgdfkgdbjkbsb");
    print(e);
    return null;
  }
}



Future<void> signOutGoogle() async {
  await googleSignIn.signOut();
  print("Google Account Signed Out");
}
