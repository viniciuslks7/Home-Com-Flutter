// Firebase Cloud Messaging Service Worker — Aurora Hub
// Necessário para receber notificações push em segundo plano na web.

importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js");

// Configuração do projeto Firebase (mesmos valores de firebase_options.dart)
firebase.initializeApp({
  apiKey: "AIzaSyB6m6E4b1Nx8qjJ-o5-LB8fLYE47cNdQlg",
  appId: "1:179675113530:web:163090c5a94baeb5f2ed03",
  messagingSenderId: "179675113530",
  projectId: "flutter-boer",
  authDomain: "flutter-boer.firebaseapp.com",
  storageBucket: "flutter-boer.appspot.com",
});

const messaging = firebase.messaging();

// Lida com notificações em background na Web
messaging.onBackgroundMessage(function(payload) {
  console.log("[firebase-messaging-sw.js] Mensagem em background: ", payload);
  const notificationTitle = payload.notification?.title || "Aurora Hub";
  const notificationOptions = {
    body: payload.notification?.body || "Você tem uma nova notificação.",
    icon: "/icons/Icon-192.png",
  };

  return self.registration.showNotification(notificationTitle, notificationOptions);
});
