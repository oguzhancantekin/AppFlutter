

auth nasıl çalışyıor:
AuthRepositoryImpl oluşturulurken constructurda checkInitialAuthStatus(); çağırılıyor
auth_bloc _authStatusSubscription ile dinliyor IAuthRepository deki   Stream<AuthStatus> get status'ü
_onAuthStatusChanged çalıştırılıyor
GoRouter refreshListenable class var o classın değişkeni bloc.authstatusu dinliyor zaten (bloc.stream var çok önemli bu authBloc .stream)
GoRouter refreshListenable çalışınca da yani değer değişince redirect fonksiyonunu çalıştırıyor
redirect de pushlama yapıyor
bir diğer özet
1.authbloc var
2. go router parametre olarak authbloc alıyor
3.  go router refreshListenable ile authbloc streamini dinliyor
3. AuthRepositoryImpl in StreamController<AuthStatus>u var ve constructurında
checkInitialAuthStatus(); var
4.  // Repository'deki stream'i dinlemeye başla
_authStatusSubscription = _authRepository.status.listen(
(status) => add(AuthStatusChanged(status)), //fonksiyon eklendi
); var authbloc consturctırında
https://aistudio.google.com/prompts/1OxLl5EJQHJpnRrM-ObsnVZAPvQpKxRPP

bloc nasıl çalışıyor
event state ve bloc olmak üzere üç kısım var
eventte o page deki veri tutuluyor genelde ui ı etkileyen
event te ise fonksiyonlar tutuluyor ama içi boş şekilde class olarak
bloc da ise içi dolduruluyor.
blocprovider blocu widget ağacına tanıtıyor
blocbuilder widget rebuidlinde çalışıyor
(buildwhen önemli)
bloclistener fonksiyon çalıştırmada çalışyor
(listenwhen önemli)