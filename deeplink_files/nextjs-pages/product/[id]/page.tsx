// Landing page for https://momsmilk.app/product/{id}
// Shown when the app is not installed (installed apps open the link directly).
const API = 'https://staging.momsmilk.app'; // TODO: production API base
const PLAY_URL = 'https://play.google.com/store/apps/details?id=com.app.momsmilk';
const APPSTORE_URL = 'https://apps.apple.com/app/idTODO'; // TODO

export default async function ProductPage({ params }: { params: { id: string } }) {
  let item: any = null;
  try {
    const res = await fetch(`${API}/marketplace/listings/${params.id}`, { cache: 'no-store' });
    if (res.ok) item = await res.json();
  } catch {}

  return (
    <main style={{ maxWidth: 480, margin: '40px auto', padding: 16, fontFamily: 'sans-serif' }}>
      <h1>{item?.title ?? 'Momsmilk listing'}</h1>
      {item?.price != null && <p>{item.currency?.symbol ?? ''}{item.price}</p>}
      <p>Open this listing in the Momsmilk app.</p>
      <p><a href={PLAY_URL}>Get it on Google Play</a></p>
      <p><a href={APPSTORE_URL}>Download on the App Store</a></p>
    </main>
  );
}
