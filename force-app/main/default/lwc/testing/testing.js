// // 

// import { LightningElement, api, track, wire } from 'lwc';
// import { getRecord } from 'lightning/uiRecordApi';
// import { ShowToastEvent } from 'lightning/platformShowToastEvent';
// import { refreshApex } from '@salesforce/apex';

// const API_VERSION = 'v60.0';

// export default class PhotoIdFileOnly extends LightningElement {
//   @api recordId;

//   @track status = 'Waiting for record...';
//   @track error;

//   previewUrl;

//   _wiredResult;
//   _isProcessing = false;
//   _lastUrl = null;
//   _pollId = null;

//   // -------------------- WIRE: Lead.Photo_ID_URL__c --------------------
//   @wire(getRecord, { recordId: '$recordId', fields: ['Lead.Photo_ID_URL__c'] })
//   wiredLead(result) {
//     this._wiredResult = result;
//     const { data, error } = result;

//     if (error) {
//       this.error = this.cleanError(error);
//       this.status = '❌ Failed to read Lead.';
//       return;
//     }
//     if (!data) return;

//     const rawUrl = data.fields?.Photo_ID_URL__c?.value
//       ? String(data.fields.Photo_ID_URL__c.value).trim()
//       : null;

//     if (!rawUrl) {
//       this.status = 'Photo_ID_URL__c is empty. Waiting...';
//       this.previewUrl = null;
//       return;
//     }

//     // Preview always (even if attach fails)
//     this.previewUrl = this.makePreviewUrl(rawUrl);

//     // Auto-run once per URL
//     if (!this._isProcessing && rawUrl !== this._lastUrl) {
//       this._lastUrl = rawUrl;
//       this.run(rawUrl);
//     }
//   }

//   // -------------------- AUTO REFRESH (poll 60s) --------------------
//   connectedCallback() {
//     this._pollId = setInterval(() => {
//       if (this._wiredResult && !this._isProcessing) {
//         refreshApex(this._wiredResult);
//       }
//     }, 4000);

//     setTimeout(() => {
//       if (this._pollId) clearInterval(this._pollId);
//       this._pollId = null;
//     }, 60000);
//   }

//   disconnectedCallback() {
//     if (this._pollId) clearInterval(this._pollId);
//     this._pollId = null;
//   }

//   // -------------------- MAIN RUN --------------------
//   async run(rawUrl) {
//     this._isProcessing = true;
//     this.error = null;

//     try {
//       const lockKey = this.makeKey(this.recordId, rawUrl);
//       if (localStorage.getItem(lockKey) === 'done') {
//         this.status = 'Already processed for this URL on this browser.';
//         return;
//       }

//       this.status = 'Downloading image and creating Salesforce File...';

//       const ok = await this.tryCreateContentVersion(rawUrl);

//       if (ok) {
//         this.status = `✅ File created: idv_Photo_ID_${this.recordId}`;
//         this.toast('Success', `Created File: idv_Photo_ID_${this.recordId}`, 'success');
//         localStorage.setItem(lockKey, 'done');
//       } else {
//         // show the REAL reason (not generic)
//         this.status = '❌ File not created.';
//         this.toast('Error', this.error || 'Download/upload failed.', 'error');
//       }
//     } catch (e) {
//       this.error = this.cleanError(e);
//       this.status = '❌ Failed.';
//       this.toast('Error', this.error, 'error');
//     } finally {
//       this._isProcessing = false;
//     }
//   }

//   // -------------------- Create ContentVersion (Files) --------------------
//   async tryCreateContentVersion(rawUrl) {
//     const attempted = [];

//     try {
//       let downloadUrl = this.normalizeDownloadUrl(rawUrl);

//       // 1) Try primary URL
//       let dlRes = await this.fetchWithDiagnostics(downloadUrl, attempted);

//       // 2) If primary failed AND Dropbox -> fallback
//       if (!dlRes && rawUrl.includes('dropbox.com')) {
//         const fallback = this.toDropboxRawFallback(rawUrl);
//         dlRes = await this.fetchWithDiagnostics(fallback, attempted);
//         downloadUrl = fallback;
//       }

//       // 3) No response = blocked at browser layer (CORS/CSP/Network)
//       if (!dlRes) {
//         this.error =
//           `Browser blocked the download request (likely CORS/CSP).\n` +
//           `Tried:\n- ${attempted.join('\n- ')}`;
//         return false;
//       }

//       // 4) Response returned but not OK
//       if (!dlRes.ok) {
//         const text = await this.safeText(dlRes);
//         this.error =
//           `Download failed: HTTP ${dlRes.status} ${dlRes.statusText}\n` +
//           `URL: ${downloadUrl}\n` +
//           `Body preview: ${text ? text.slice(0, 300) : '(no body)'}`;
//         return false;
//       }

//       // 5) Must be image/*
//       const ct = (dlRes.headers.get('content-type') || '').toLowerCase();
//       if (!ct.startsWith('image/')) {
//         const text = await this.safeText(dlRes);
//         this.error =
//           `Not an image response.\n` +
//           `content-type=${ct || '(blank)'}\n` +
//           `URL: ${downloadUrl}\n` +
//           `Body preview: ${text ? text.slice(0, 300) : '(no body)'}`;
//         return false;
//       }

//       // 6) Read blob
//       const blob = await dlRes.blob();
//       if (!blob || blob.size === 0) {
//         this.error = `Downloaded blob is empty.\nURL: ${downloadUrl}`;
//         return false;
//       }

//       // 7) Use correct extension for Salesforce preview
//       const ext = this.extFromContentType(ct) || this.extFromUrl(downloadUrl) || 'jpg';
//       const fileName = `Photo_ID.${ext}`;

//       // Your exact naming pattern
//       const entity = {
//         Title: `idv_Photo_ID_${this.recordId}`,
//         PathOnClient: fileName,
//         FirstPublishLocationId: this.recordId
//       };

//       // 8) Upload to ContentVersion via REST (multipart form-data)
//       const form = new FormData();
//       form.append('entity_content', new Blob([JSON.stringify(entity)], { type: 'application/json' }));
//       form.append('VersionData', blob, fileName);

//       const res = await fetch(`/services/data/${API_VERSION}/sobjects/ContentVersion`, {
//         method: 'POST',
//         body: form,
//         credentials: 'same-origin',
//         headers: { Accept: 'application/json' }
//       });

//       if (!res.ok) {
//         const t = await this.safeText(res);
//         this.error = `Upload failed: HTTP ${res.status} ${res.statusText}\n${t || ''}`.trim();
//         return false;
//       }

//       return true;
//     } catch (e) {
//       const msg = this.cleanError(e);
//       this.error =
//         `Unexpected error while downloading/uploading.\n` +
//         `Error: ${msg}\n` +
//         (attempted.length ? `Tried:\n- ${attempted.join('\n- ')}` : '');
//       console.error('PhotoIdFileOnly error:', e);
//       return false;
//     }
//   }

//   async fetchWithDiagnostics(url, attempted) {
//     attempted.push(url);
//     try {
//       return await fetch(url, { method: 'GET', mode: 'cors' });
//     } catch (e) {
//       // Usually “TypeError: Failed to fetch” (CORS/CSP/Network)
//       console.warn('Fetch blocked/failed for URL:', url, e);
//       return null;
//     }
//   }

//   // -------------------- Preview URL --------------------
//   makePreviewUrl(rawUrl) {
//     const u = String(rawUrl || '').trim();

//     // Google Drive preview thumbnail (works for <img>, even if fetch bytes fails)
//     if (u.includes('drive.google.com')) {
//       const m = u.match(/\/d\/([a-zA-Z0-9_-]+)/) || u.match(/[?&]id=([a-zA-Z0-9_-]+)/);
//       if (m && m[1]) return `https://drive.google.com/thumbnail?id=${m[1]}&sz=w1200`;
//     }

//     // Dropbox preview: raw URL
//     if (u.includes('dropbox.com')) {
//       return this.toDropboxRawPrimary(u);
//     }

//     return u;
//   }

//   // -------------------- Download URL --------------------
//   normalizeDownloadUrl(rawUrl) {
//     const u = String(rawUrl || '').trim();

//     // Dropbox: direct bytes
//     if (u.includes('dropbox.com')) {
//       return this.toDropboxRawPrimary(u);
//     }

//     // Google Drive: direct download (often CORS-blocked)
//     if (u.includes('drive.google.com')) {
//       const m = u.match(/\/d\/([a-zA-Z0-9_-]+)/) || u.match(/[?&]id=([a-zA-Z0-9_-]+)/);
//       if (m && m[1]) return `https://drive.google.com/uc?export=download&id=${m[1]}`;
//     }

//     // Otherwise: whatever the user gave (may fail)
//     return u;
//   }

//   // Dropbox primary raw:
//   // www.dropbox.com -> dl.dropboxusercontent.com + raw=1
//   toDropboxRawPrimary(url) {
//     let u = String(url || '').trim();
//     u = u.replace('www.dropbox.com', 'dl.dropboxusercontent.com');

//     // remove dl/raw params only (keep rlkey etc.)
//     u = u.replace(/([?&])(dl|raw)=\d/gi, '$1').replace(/[?&]$/, '');

//     return u.includes('?') ? `${u}&raw=1` : `${u}?raw=1`;
//   }

//   // Dropbox fallback raw (same domain, force raw=1)
//   toDropboxRawFallback(url) {
//     let u = String(url || '').trim();

//     u = u.replace(/([?&])(dl|raw)=\d/gi, '$1').replace(/[?&]$/, '');
//     return u.includes('?') ? `${u}&raw=1` : `${u}?raw=1`;
//   }

//   // -------------------- Helpers --------------------
//   extFromContentType(ct) {
//     if (!ct) return null;
//     if (ct.includes('jpeg')) return 'jpg';
//     if (ct.includes('png')) return 'png';
//     if (ct.includes('webp')) return 'webp';
//     if (ct.includes('gif')) return 'gif';
//     return null;
//   }

//   extFromUrl(url) {
//     try {
//       const u = new URL(url);
//       const m = (u.pathname || '').match(/\.([a-zA-Z0-9]+)$/);
//       return m && m[1] ? m[1].toLowerCase() : null;
//     } catch {
//       return null;
//     }
//   }

//   makeKey(recordId, url) {
//     return `photoIdCV:${recordId}:${this.simpleHash(url)}`;
//   }

//   simpleHash(s) {
//     let h = 0;
//     for (let i = 0; i < s.length; i++) {
//       h = (h << 5) - h + s.charCodeAt(i);
//       h |= 0;
//     }
//     return String(h);
//   }

//   async safeText(res) {
//     try { return await res.text(); } catch { return ''; }
//   }

//   cleanError(err) {
//     if (!err) return 'Unknown error';
//     if (typeof err === 'string') return err;
//     if (err.body?.message) return err.body.message;
//     if (err.message) return err.message;
//     try { return JSON.stringify(err); } catch { return 'Unknown error'; }
//   }

//   toast(title, message, variant) {
//     this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
//   }
// }
// import { LightningElement, api, track, wire } from 'lwc';
// import { NavigationMixin } from 'lightning/navigation';
// import { getRecord, updateRecord } from 'lightning/uiRecordApi';
// import { ShowToastEvent } from 'lightning/platformShowToastEvent';
// import { refreshApex } from '@salesforce/apex';

// const FIELDS = ['Lead.Photo_ID_URL__c'];

// export default class PhotoIdDownloader extends NavigationMixin(LightningElement) {
//   @api recordId;

//   @track status = 'Waiting for record...';
//   @track error;

//   @track photoUrl;
//   @track previewUrl;
//   @track provider = 'unknown';
//   @track downloadUrl;

//   _wiredResult;

//   // Run only once per page load
//   _initialChecked = false;
//   _autoOpenedOnce = false;

//   // LWC lightning-file-upload supports array of extensions
//   acceptedFormats = ['.jpg', '.jpeg', '.png', '.webp', '.gif'];

//   get showUploader() {
//     return !!this.photoUrl;
//   }

//   get disableOpen() {
//     return !this.downloadUrl;
//   }

//   get targetTitle() {
//     return `idv_Photo_ID_${this.recordId}`;
//   }

//   get providerLabel() {
//     if (this.provider === 'google_drive') return 'Google Drive';
//     if (this.provider === 'dropbox') return 'Dropbox';
//     if (this.provider === 'onedrive') return 'OneDrive / SharePoint';
//     if (this.provider === 'direct') return 'Direct Image URL';
//     return 'Unknown';
//   }

//   @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
//   wiredLead(result) {
//     this._wiredResult = result;
//     const { data, error } = result;

//     if (error) {
//       this.error = this.cleanError(error);
//       this.status = '❌ Failed to read Lead.';
//       return;
//     }
//     if (!data) return;

//     const rawUrl = data.fields?.Photo_ID_URL__c?.value
//       ? String(data.fields.Photo_ID_URL__c.value).trim()
//       : null;

//     this.photoUrl = rawUrl || null;

//     if (!rawUrl) {
//       this.previewUrl = null;
//       this.downloadUrl = null;
//       this.provider = 'unknown';
//       this.status = 'Photo_ID_URL__c is empty. Nothing to do.';
//       return;
//     }

//     const built = this.buildUrls(rawUrl);
//     this.provider = built.provider;
//     this.previewUrl = built.previewUrl;
//     this.downloadUrl = built.downloadUrl;

//     // Only first load: attempt auto-open once (may be blocked by popup rules)
//     if (!this._initialChecked) {
//       this._initialChecked = true;

//       if (!this._autoOpenedOnce && this.downloadUrl) {
//         this._autoOpenedOnce = true;
//         this.status = 'URL found. Attempting to open download link... (If blocked, click the button)';
//         this.tryAutoOpen(this.downloadUrl);
//       } else {
//         this.status = 'URL found. Click "Open Download Link" to download.';
//       }
//     } else {
//       this.status = 'URL found. Ready.';
//     }
//   }

//   async handleRefresh() {
//     this.error = null;
//     this.status = 'Refreshing record...';
//     if (this._wiredResult) {
//       await refreshApex(this._wiredResult);
//     }
//   }

//   handleOpenDownload() {
//     if (!this.downloadUrl) {
//       this.toast('Error', 'No download URL could be generated for this link.', 'error');
//       return;
//     }
//     this.status = 'Opening download link...';
//     this.openUrl(this.downloadUrl);
//   }

//   // Upload finished -> auto rename the File (ContentDocument Title)
//   async handleUploadFinished(event) {
//     try {
//       const files = event.detail.files || [];
//       if (!files.length) return;

//       const docId = files[0].documentId; // ContentDocument Id

//       await updateRecord({
//         fields: {
//           Id: docId,
//           Title: this.targetTitle
//         }
//       });

//       this.toast('Success', `Uploaded + renamed to: ${this.targetTitle}`, 'success');
//       this.status = `✅ Uploaded and renamed: ${this.targetTitle}`;
//     } catch (e) {
//       this.error = this.cleanError(e);
//       this.toast('Error', this.error, 'error');
//       this.status = '❌ Upload finished but rename failed.';
//     }
//   }

//   // Provider URL builder (preview + download)
//   buildUrls(rawUrl) {
//     const u = String(rawUrl || '').trim();

//     // Dropbox
//     if (u.includes('dropbox.com') || u.includes('dropboxusercontent.com')) {
//       const raw = this.toDropboxRawPrimary(u);
//       return {
//         provider: 'dropbox',
//         previewUrl: raw,
//         downloadUrl: raw
//       };
//     }

//     // Google Drive
//     if (u.includes('drive.google.com') || u.includes('docs.google.com')) {
//       const fileId =
//         (u.match(/\/d\/([a-zA-Z0-9_-]+)/) || [])[1] ||
//         (u.match(/[?&]id=([a-zA-Z0-9_-]+)/) || [])[1];

//       if (!fileId) {
//         return { provider: 'google_drive', previewUrl: u, downloadUrl: null };
//       }

//       return {
//         provider: 'google_drive',
//         previewUrl: `https://drive.google.com/thumbnail?id=${fileId}&sz=w1200`,
//         downloadUrl: `https://drive.google.com/uc?export=download&id=${fileId}`
//       };
//     }

//     // OneDrive / SharePoint (best effort)
//     if (u.includes('1drv.ms') || u.includes('onedrive.live.com') || u.includes('sharepoint.com')) {
//       const dl = u.includes('download=1') ? u : (u.includes('?') ? `${u}&download=1` : `${u}?download=1`);
//       return {
//         provider: 'onedrive',
//         previewUrl: u,
//         downloadUrl: dl
//       };
//     }

//     // Strict direct image URL (ends with image extension)
//     const direct = this.buildDirectImageUrls(u);
//     if (direct) return direct;

//     // Unknown
//     return { provider: 'unknown', previewUrl: u, downloadUrl: null };
//   }

//   buildDirectImageUrls(u) {
//     try {
//       const parsed = new URL(u);
//       const m = (parsed.pathname || '').match(/\.([a-zA-Z0-9]+)$/);
//       const ext = m && m[1] ? m[1].toLowerCase() : null;

//       const okExt = ['jpg', 'jpeg', 'png', 'webp', 'gif'];
//       if (!ext || !okExt.includes(ext)) return null;

//       return { provider: 'direct', previewUrl: u, downloadUrl: u };
//     } catch {
//       return null;
//     }
//   }

//   // Dropbox: www.dropbox.com -> dl.dropboxusercontent.com + raw=1
//   toDropboxRawPrimary(url) {
//     let u = String(url || '').trim();
//     u = u.replace('www.dropbox.com', 'dl.dropboxusercontent.com');
//     u = u.replace(/([?&])(dl|raw)=\d/gi, '$1').replace(/[?&]$/, '');
//     return u.includes('?') ? `${u}&raw=1` : `${u}?raw=1`;
//   }

//   // Navigation helpers
//   tryAutoOpen(url) {
//     try {
//       const win = window.open(url, '_blank');
//       if (!win) {
//         this.toast('Info', 'Browser blocked auto-open. Click "Open Download Link".', 'info');
//         this.status = 'Auto-open blocked. Click "Open Download Link".';
//       }
//     } catch {
//       this.openUrl(url);
//     }
//   }

//   openUrl(url) {
//     this[NavigationMixin.Navigate]({
//       type: 'standard__webPage',
//       attributes: { url }
//     });
//   }

//   handleImgError() {
//     if (!this.error) {
//       this.error =
//         'Preview failed. The link may not be publicly accessible, or CSP Trusted Site for img-src is missing.';
//     }
//   }

//   toast(title, message, variant) {
//     this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
//   }

//   cleanError(err) {
//     if (!err) return 'Unknown error';
//     if (typeof err === 'string') return err;
//     if (err.body?.message) return err.body.message;
//     if (err.message) return err.message;
//     try { return JSON.stringify(err); } catch { return 'Unknown error'; }
//   }
// }
// import { LightningElement, api, track, wire } from 'lwc';
// import { getRecord, updateRecord } from 'lightning/uiRecordApi';
// import { ShowToastEvent } from 'lightning/platformShowToastEvent';

// const FIELDS = ['Lead.Photo_ID_URL__c'];

// export default class PhotoIdDownloader extends LightningElement {
//   @api recordId;

//   @track status = 'Waiting for record...';
//   @track photoUrl;
//   @track previewUrl;
//   @track downloadUrl;

//   @track showModal = false;
//   @track showUploader = false;

//   acceptedFormats = ['.jpg', '.jpeg', '.png', '.webp', '.gif'];

//   get sessionKey() {
//     return `photoId:firstload:${this.recordId}`;
//   }

//   @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
//   wiredLead({ data, error }) {
//     if (error) {
//       this.status = '❌ Failed to read Lead.';
//       this.toast('Error', this.cleanError(error), 'error');
//       return;
//     }
//     if (!data) return;

//     const raw = data.fields?.Photo_ID_URL__c?.value
//       ? String(data.fields.Photo_ID_URL__c.value).trim()
//       : null;

//     this.photoUrl = raw || null;

//     if (!raw) {
//       this.status = 'Photo_ID_URL__c is empty.';
//       this.previewUrl = null;
//       this.downloadUrl = null;
//       this.showModal = false;
//       this.showUploader = false;
//       return;
//     }

//     const built = this.buildUrls(raw);
//     this.previewUrl = built.previewUrl;
//     this.downloadUrl = built.downloadUrl;

//     // ✅ First time page load only: show popup + uploader
//     if (sessionStorage.getItem(this.sessionKey) !== 'done') {
//       sessionStorage.setItem(this.sessionKey, 'done');
//       this.showModal = true;
//       this.showUploader = true;
//       this.status = 'Link found. Click Download, then upload.';
//     } else {
//       this.showUploader = true;
//       this.status = 'Ready.';
//     }
//   }

//   closeModal() {
//     this.showModal = false;
//   }

//   handleDownload() {
//     if (!this.downloadUrl) {
//       this.toast('Error', 'Could not generate a download URL for this link.', 'error');
//       return;
//     }

//     // ✅ Download in SAME TAB (no new tab)
//     this.status = 'Starting download...';
//     const started = this.triggerBrowserDownload(this.downloadUrl);

//     if (!started) {
//       this.toast('Info', 'If download did not start, your provider may require opening the link manually.', 'info');
//     }
//   }

//   // After upload: rename File title to your required pattern
//   async handleUploadFinished(event) {
//     try {
//       const files = event.detail.files || [];
//       if (!files.length) return;

//       const docId = files[0].documentId;

//       await updateRecord({
//         fields: {
//           Id: docId,
//           Title: `idv_Photo_ID_${this.recordId}`
//         }
//       });

//       this.toast('Success', `Uploaded + renamed: idv_Photo_ID_${this.recordId}`, 'success');
//       this.status = `✅ Uploaded: idv_Photo_ID_${this.recordId}`;
//       this.showModal = false;
//     } catch (e) {
//       this.toast('Error', this.cleanError(e), 'error');
//       this.status = '❌ Upload done but rename failed.';
//     }
//   }

//   /**
//    * Tries to start a browser download WITHOUT opening a new tab.
//    * 1) Hidden <a download> click (best; may be ignored for cross-origin)
//    * 2) Fallback: navigate current tab to URL (still no new tab, but will leave Salesforce page)
//    */
//   triggerBrowserDownload(url) {
//     try {
//       // Attempt #1: anchor click (no new tab)
//       const a = document.createElement('a');
//       a.href = url;
//       a.target = '_self';     // ensure not new tab
//       a.rel = 'noopener';
//       a.download = '';        // hint to download (may be ignored cross-origin)
//       a.style.display = 'none';
//       document.body.appendChild(a);
//       a.click();
//       document.body.removeChild(a);
//       return true;
//     } catch (e) {
//       // Attempt #2: hard navigation in same tab
//       try {
//         window.location.assign(url);
//         return true;
//       } catch {
//         return false;
//       }
//     }
//   }

//   // ---------- Provider handling (Drive + Dropbox + OneDrive best effort) ----------
//   buildUrls(rawUrl) {
//     const u = String(rawUrl || '').trim();

//     // Dropbox:
//     // Use dl=1 to force download more reliably than raw=1 in some cases.
//     if (u.includes('dropbox.com') || u.includes('dropboxusercontent.com')) {
//       const dl = this.toDropboxDl1(u);
//       const preview = this.toDropboxRaw(u);
//       return { previewUrl: preview, downloadUrl: dl };
//     }

//     // Google Drive:
//     // Preview: thumbnail
//     // Download: uc?export=download&id=
//     if (u.includes('drive.google.com') || u.includes('docs.google.com')) {
//       const fileId =
//         (u.match(/\/d\/([a-zA-Z0-9_-]+)/) || [])[1] ||
//         (u.match(/[?&]id=([a-zA-Z0-9_-]+)/) || [])[1];

//       if (!fileId) return { previewUrl: u, downloadUrl: null };

//       return {
//         previewUrl: `https://drive.google.com/thumbnail?id=${fileId}&sz=w1200`,
//         downloadUrl: `https://drive.google.com/uc?export=download&id=${fileId}`
//       };
//     }

//     // OneDrive/SharePoint:
//     // Best-effort: download=1
//     if (u.includes('1drv.ms') || u.includes('onedrive.live.com') || u.includes('sharepoint.com')) {
//       const dl = u.includes('download=1') ? u : (u.includes('?') ? `${u}&download=1` : `${u}?download=1`);
//       return { previewUrl: u, downloadUrl: dl };
//     }

//     // default
//     return { previewUrl: u, downloadUrl: u };
//   }

//   // Dropbox preview (raw=1)
//   toDropboxRaw(url) {
//     let u = String(url || '').trim();
//     u = u.replace('www.dropbox.com', 'dl.dropboxusercontent.com');
//     u = u.replace(/([?&])(dl|raw)=\d/gi, '$1').replace(/[?&]$/, '');
//     return u.includes('?') ? `${u}&raw=1` : `${u}?raw=1`;
//   }

//   // Dropbox force download (dl=1)
//   toDropboxDl1(url) {
//     let u = String(url || '').trim();
//     // keep on www.dropbox.com; dl=1 generally forces download UI/behavior
//     u = u.replace(/([?&])dl=\d/gi, '$1').replace(/[?&]$/, '');
//     return u.includes('?') ? `${u}&dl=1` : `${u}?dl=1`;
//   }

//   // ---------- Utils ----------
//   toast(title, message, variant) {
//     this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
//   }

//   cleanError(err) {
//     if (!err) return 'Unknown error';
//     if (typeof err === 'string') return err;
//     if (err.body?.message) return err.body.message;
//     if (err.message) return err.message;
//     try { return JSON.stringify(err); } catch { return 'Unknown error'; }
//   }
// }



// import { LightningElement, api, track, wire } from 'lwc';
// import { getRecord, updateRecord } from 'lightning/uiRecordApi';
// import { ShowToastEvent } from 'lightning/platformShowToastEvent';

// const FIELDS = ['Lead.Photo_ID_URL__c'];

// export default class PhotoIdDownloader extends LightningElement {
//   @api recordId;

//   @track status = 'Waiting for record...';
//   @track error;

//   @track photoUrl;
//   @track previewUrl;
//   @track downloadUrl;

//   @track showModal = false;
//   @track showUploader = false;

//   acceptedFormats = ['.jpg', '.jpeg', '.png', '.webp', '.gif'];

//   get targetTitle() {
//     return `idv_Photo_ID_${this.recordId}`;
//   }

//   get sessionKey() {
//     return `photoId:firstload:${this.recordId}`;
//   }

//   @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
//   wiredLead({ data, error }) {
//     if (error) {
//       this.error = this.cleanError(error);
//       this.status = '❌ Failed to read Lead.';
//       return;
//     }
//     if (!data) return;

//     const raw = data.fields?.Photo_ID_URL__c?.value
//       ? String(data.fields.Photo_ID_URL__c.value).trim()
//       : null;

//     this.photoUrl = raw || null;

//     if (!raw) {
//       this.previewUrl = null;
//       this.downloadUrl = null;
//       this.showModal = false;
//       this.showUploader = false;
//       this.status = 'Photo_ID_URL__c is empty.';
//       return;
//     }

//     const built = this.buildUrls(raw);
//     this.previewUrl = built.previewUrl;
//     this.downloadUrl = built.downloadUrl;

//     // ✅ First-time page load (per session): show modal + uploader
//     if (sessionStorage.getItem(this.sessionKey) !== 'done') {
//       sessionStorage.setItem(this.sessionKey, 'done');

//       this.showModal = true;
//       this.showUploader = true;
//       this.status = 'Photo ID link found. Click Download, then upload.';
//     } else {
//       this.showUploader = true;
//       this.status = 'Ready.';
//     }
//   }

//   closeModal() {
//     this.showModal = false;
//   }

//   handleDownload() {
//     if (!this.downloadUrl) {
//       this.toast('Error', 'Could not generate a download URL for this link.', 'error');
//       return;
//     }

//     this.status = 'Starting download...';

//     // Start download (same tab, best effort)
//     this.triggerBrowserDownload(this.downloadUrl);

//     // ✅ Close modal immediately (we cannot detect download finish reliably)
//     this.showModal = false;

//     // ✅ Ensure uploader is visible
//     this.showUploader = true;

//     // ✅ Tell user next step
//     this.toast(
//       'Next step',
//       'Download started. Now upload the downloaded Photo ID using the upload button below.',
//       'info'
//     );

//     this.status = 'Download started. Please upload the downloaded file below.';

//     // Optional: scroll to upload
//     setTimeout(() => {
//       const uploader = this.template.querySelector('lightning-file-upload');
//       if (uploader) uploader.scrollIntoView({ behavior: 'smooth', block: 'center' });
//     }, 200);
//   }

//   // Rename the uploaded File title to your pattern
//   async handleUploadFinished(event) {
//     try {
//       const files = event.detail.files || [];
//       if (!files.length) return;

//       const docId = files[0].documentId; // ContentDocument Id

//       await updateRecord({
//         fields: {
//           Id: docId,
//           Title: this.targetTitle
//         }
//       });

//       this.toast('Success', `Uploaded + renamed: ${this.targetTitle}`, 'success');
//       this.status = `✅ Uploaded: ${this.targetTitle}`;
//     } catch (e) {
//       this.error = this.cleanError(e);
//       this.toast('Error', this.error, 'error');
//       this.status = '❌ Upload finished but rename failed.';
//     }
//   }

//   // Try to download in SAME TAB without opening a new tab.
//   // Note: Some providers (Google Drive) may still show a page — provider controls behavior.
//   triggerBrowserDownload(url) {
//     try {
//       const a = document.createElement('a');
//       a.href = url;
//       a.target = '_self';
//       a.rel = 'noopener';
//       a.download = ''; // hint; may be ignored cross-origin
//       a.style.display = 'none';
//       document.body.appendChild(a);
//       a.click();
//       document.body.removeChild(a);
//       return true;
//     } catch {
//       try {
//         window.location.assign(url);
//         return true;
//       } catch {
//         return false;
//       }
//     }
//   }

//   // Build preview+download URLs (Drive/Dropbox/OneDrive best-effort)
//   buildUrls(rawUrl) {
//     const u = String(rawUrl || '').trim();

//     // Dropbox: download = dl=1, preview = raw
//     if (u.includes('dropbox.com') || u.includes('dropboxusercontent.com')) {
//       return {
//         previewUrl: this.toDropboxRaw(u),
//         downloadUrl: this.toDropboxDl1(u)
//       };
//     }

//     // Google Drive
//     if (u.includes('drive.google.com') || u.includes('docs.google.com')) {
//       const fileId =
//         (u.match(/\/d\/([a-zA-Z0-9_-]+)/) || [])[1] ||
//         (u.match(/[?&]id=([a-zA-Z0-9_-]+)/) || [])[1];

//       if (!fileId) {
//         return { previewUrl: u, downloadUrl: null };
//       }

//       return {
//         previewUrl: `https://drive.google.com/thumbnail?id=${fileId}&sz=w1200`,
//         downloadUrl: `https://drive.google.com/uc?export=download&id=${fileId}`
//       };
//     }

//     // OneDrive/SharePoint best-effort
//     if (u.includes('1drv.ms') || u.includes('onedrive.live.com') || u.includes('sharepoint.com')) {
//       const dl = u.includes('download=1') ? u : (u.includes('?') ? `${u}&download=1` : `${u}?download=1`);
//       return { previewUrl: u, downloadUrl: dl };
//     }

//     // Default
//     return { previewUrl: u, downloadUrl: u };
//   }

//   // Dropbox preview (raw=1)
//   toDropboxRaw(url) {
//     let u = String(url || '').trim();
//     u = u.replace('www.dropbox.com', 'dl.dropboxusercontent.com');
//     u = u.replace(/([?&])(dl|raw)=\d/gi, '$1').replace(/[?&]$/, '');
//     return u.includes('?') ? `${u}&raw=1` : `${u}?raw=1`;
//   }

//   // Dropbox forced download (dl=1)
//   toDropboxDl1(url) {
//     let u = String(url || '').trim();
//     u = u.replace(/([?&])dl=\d/gi, '$1').replace(/[?&]$/, '');
//     return u.includes('?') ? `${u}&dl=1` : `${u}?dl=1`;
//   }

//   handleImgError() {
//     // Preview can fail if private link or CSP img-src not set.
//     if (!this.error) {
//       this.error = 'Preview failed. The link may be private or not publicly viewable.';
//     }
//   }

//   toast(title, message, variant) {
//     this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
//   }

//   cleanError(err) {
//     if (!err) return 'Unknown error';
//     if (typeof err === 'string') return err;
//     if (err.body?.message) return err.body.message;
//     if (err.message) return err.message;
//     try { return JSON.stringify(err); } catch { return 'Unknown error'; }
//   }
// }


import { LightningElement, api, track, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import createNoteAndExternalFile from '@salesforce/apex/PhotoIdExternalLinkService.createNoteAndExternalFile';

const FIELDS = ['Lead.Photo_ID_URL__c'];

export default class PhotoIdExternalLink extends LightningElement {
  @api recordId;

  @track status = 'Waiting for record...';
  @track error;

  previewUrl;
  _isProcessing = false;
  _lastUrl = null;

  get sessionKey() {
    return `photoId:external:${this.recordId}`;
  }

  @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
  wiredLead({ data, error }) {
    if (error) {
      this.error = this.cleanError(error);
      this.status = '❌ Failed to read Lead.';
      return;
    }
    if (!data) return;

    const rawUrl = data.fields?.Photo_ID_URL__c?.value
      ? String(data.fields.Photo_ID_URL__c.value).trim()
      : null;

    if (!rawUrl) {
      this.status = 'Photo_ID_URL__c is empty.';
      this.previewUrl = null;
      return;
    }

    // Preview (best effort)
    this.previewUrl = this.makePreviewUrl(rawUrl);

    // ✅ run once per page session per URL
    if (!this._isProcessing && rawUrl !== this._lastUrl && sessionStorage.getItem(this.sessionKey) !== rawUrl) {
      this._lastUrl = rawUrl;
      sessionStorage.setItem(this.sessionKey, rawUrl);
      this.run(rawUrl);
    } else {
      this.status = 'Ready.';
    }
  }

  async run(rawUrl) {
    this._isProcessing = true;
    this.error = null;

    try {
      this.status = 'Creating Note + External File link...';

      const res = await createNoteAndExternalFile({ leadId: this.recordId, rawUrl });

      if (res?.noteCreated && res?.fileCreated) {
        this.status = '✅ Note + External File created.';
        this.toast('Success', res.message || 'Created.', 'success');
      } else {
        this.status = '⚠️ Done with warnings.';
        this.toast('Info', res?.message || 'Completed with warnings.', 'info');
      }
    } catch (e) {
      this.error = this.cleanError(e);
      this.status = '❌ Failed.';
      this.toast('Error', this.error, 'error');
    } finally {
      this._isProcessing = false;
    }
  }

  // Preview URL builder (Drive/Dropbox best effort)
  makePreviewUrl(rawUrl) {
    const u = String(rawUrl || '').trim();

    // Google Drive thumbnail preview (works if publicly viewable)
    if (u.includes('drive.google.com') || u.includes('docs.google.com')) {
      const id =
        (u.match(/\/d\/([a-zA-Z0-9_-]+)/) || [])[1] ||
        (u.match(/[?&]id=([a-zA-Z0-9_-]+)/) || [])[1];

      if (id) return `https://drive.google.com/thumbnail?id=${id}&sz=w1200`;
    }

    // Dropbox raw preview
    if (u.includes('dropbox.com')) {
      let d = u.replace('www.dropbox.com', 'dl.dropboxusercontent.com');
      d = d.replace(/([?&])(dl|raw)=\d/gi, '$1').replace(/[?&]$/, '');
      return d.includes('?') ? `${d}&raw=1` : `${d}?raw=1`;
    }

    // default: try as-is
    return u;
  }

  handleImgError() {
    this.toast(
      'Preview failed',
      'The link may be private or the provider blocks embedding. Note + File link still created.',
      'warning'
    );
  }

  toast(title, message, variant) {
    this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
  }

  cleanError(err) {
    if (!err) return 'Unknown error';
    if (typeof err === 'string') return err;
    if (err.body?.message) return err.body.message;
    if (err.message) return err.message;
    try { return JSON.stringify(err); } catch { return 'Unknown error'; }
  }
}