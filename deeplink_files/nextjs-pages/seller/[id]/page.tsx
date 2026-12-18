// Landing page for https://momsmilk.app/seller/{id}
const PLAY_URL = 'https://play.google.com/store/apps/details?id=com.app.momsmilk';
const APPSTORE_URL = 'https://apps.apple.com/app/idTODO'; // TODO

export default function SellerPage() {
  return (
    <main style={{ maxWidth: 480, margin: '40px auto', padding: 16, fontFamily: 'sans-serif' }}>
      <h1>Momsmilk profile</h1>
      <p>Open this profile in the Momsmilk app.</p>
      <p><a href={PLAY_URL}>Get it on Google Play</a></p>
      <p><a href={APPSTORE_URL}>Download on the App Store</a></p>
    </main>
  );
}
