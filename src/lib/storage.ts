import { supabase } from '../lib/supabase'
import { compressImage } from './compressImage'

// Product photos are public (they are shown on storefronts); each business
// can only write inside its own folder: <businessId>/<groupId>/<file>.
export const PRODUCTS_BUCKET = 'product-photos'
// Receipts are private. They are only ever shown through short-lived signed
// links, created for members of the business that owns the receipt.
export const RECEIPTS_BUCKET = 'receipts'
const RECEIPT_LINK_SECONDS = 60 * 60

export type UploadedReceipt = {
  filePath: string
  fileUrl: string
  fileName: string
  fileSize: number
  mimeType: string
}

export async function uploadReceipt(file: File): Promise<UploadedReceipt | null> {
  const {
    data: { user },
  } = await supabase.auth.getUser()
  if (!user) return null

  const prepared = await compressImage(file)
  const ext = prepared.type ? prepared.type.split('/').pop() || 'png' : 'png'
  const base = file.name.replace(/\.[^/.]+$/, '').replace(/[^a-zA-Z0-9._-]+/g, '-').slice(0, 80)
  const path = `${user.id}/${Date.now()}-${base}.${ext}`

  const { error } = await supabase.storage
    .from(RECEIPTS_BUCKET)
    .upload(path, prepared, { upsert: false })

  if (error) {
    console.error('Failed to upload receipt:', error)
    return null
  }

  return {
    filePath: path,
    // No permanent link is stored; signed links are created when shown.
    fileUrl: '',
    fileName: file.name,
    fileSize: file.size,
    mimeType: prepared.type,
  }
}

// Returns a map of storage path -> signed link, valid for an hour.
export async function signReceiptLinks(paths: string[]): Promise<Map<string, string>> {
  const links = new Map<string, string>()
  const unique = [...new Set(paths.filter(Boolean))]
  if (unique.length === 0) return links

  const { data, error } = await supabase.storage
    .from(RECEIPTS_BUCKET)
    .createSignedUrls(unique, RECEIPT_LINK_SECONDS)
  if (error) {
    console.error('Failed to sign receipt links:', error)
    return links
  }
  for (const entry of data ?? []) {
    if (entry.path && entry.signedUrl) links.set(entry.path, entry.signedUrl)
  }
  return links
}

export async function deleteReceiptFile(path: string): Promise<void> {
  const { error } = await supabase.storage.from(RECEIPTS_BUCKET).remove([path])
  if (error) console.error('Failed to delete receipt file:', error)
}

export async function uploadProductPhoto(
  file: File,
  businessId: string,
  groupId: string,
  index: number,
): Promise<string | null> {
  const compressed = await compressImage(file)
  const ext = compressed.type ? compressed.type.split('/').pop() || 'png' : 'png'
  const path = `${businessId}/${groupId}/${index}-${Date.now()}.${ext}`

  const { error } = await supabase.storage
    .from(PRODUCTS_BUCKET)
    .upload(path, compressed, { upsert: false })

  if (error) {
    console.error('Failed to upload photo:', error)
    return null
  }

  const {
    data: { publicUrl },
  } = supabase.storage.from(PRODUCTS_BUCKET).getPublicUrl(path)

  return publicUrl
}

export async function deleteProductPhoto(path: string): Promise<void> {
  const { error } = await supabase.storage.from(PRODUCTS_BUCKET).remove([path])
  if (error) console.error('Failed to delete photo:', error)
}

export function pathFromUrl(url: string): string | null {
  try {
    const parsed = new URL(url)
    const prefix = `/storage/v1/object/public/${PRODUCTS_BUCKET}/`
    const idx = parsed.pathname.indexOf(prefix)
    return idx >= 0 ? decodeURIComponent(parsed.pathname.slice(idx + prefix.length)) : null
  } catch {
    return null
  }
}
