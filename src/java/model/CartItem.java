package model;

import exception.ValidasiException;
import exception.WarlokException;
import util.JsonUtil;

/**
 * Kelas CartItem merepresentasikan item dalam keranjang reservasi konsumen.
 * Menerapkan Inheritance (BaseEntity), Interface (JsonSerializable), dan Association (Store & Produk).
 */
public class CartItem extends BaseEntity implements JsonSerializable {

    private int userId;
    private int storeId;
    private int productId;
    private int jumlah;

    // Association ke Store dan Produk
    private Store store;
    private Produk product;

    public CartItem() {
        super();
        this.jumlah = 1;
    }

    public int getSubtotal() {
        int hargaSatuan = (product != null) ? product.getHarga() : 0;
        return hargaSatuan * jumlah;
    }

    @Override
    public void validasi() throws WarlokException {
        if (jumlah < 1 || jumlah > 50) {
            throw new ValidasiException("Jumlah barang di keranjang harus antara 1 hingga 50.");
        }
    }

    @Override
    public String getRingkasan() {
        String namaProduk = (product != null) ? product.getNama() : ("Produk #" + productId);
        return namaProduk + " (x" + jumlah + ")";
    }

    @Override
    public String toJson() {
        return toJson("");
    }

    @Override
    public String toJson(String contextPath) {
        return "{"
                + "\"id\":" + id + ","
                + "\"user_id\":" + userId + ","
                + "\"store_id\":" + storeId + ","
                + "\"product_id\":" + productId + ","
                + "\"jumlah\":" + jumlah + ","
                + "\"subtotal\":" + getSubtotal() + ","
                + "\"product_name\":" + JsonUtil.quote(product != null ? product.getNama() : "")
                + "}";
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getStoreId() {
        return storeId;
    }

    public void setStoreId(int storeId) {
        this.storeId = storeId;
    }

    public int getProductId() {
        return productId;
    }

    public void setProductId(int productId) {
        this.productId = productId;
    }

    public int getJumlah() {
        return jumlah;
    }

    public void setJumlah(int jumlah) {
        this.jumlah = jumlah;
    }

    public Store getStore() {
        return store;
    }

    public void setStore(Store store) {
        this.store = store;
    }

    public Produk getProduct() {
        return product;
    }

    public void setProduct(Produk product) {
        this.product = product;
    }
}
