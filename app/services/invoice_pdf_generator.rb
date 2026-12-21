
require "prawn"
require "prawn/table"

class InvoicePdfGenerator
  def initialize(order_request)
    @order_request = order_request
  end

  def generate
    Prawn::Document.new(page_size: "A4", margin: 40) do |pdf|
      font_path = Rails.root.join("app/assets/fonts/DejaVuSans.ttf")

      pdf.font_families.update(
        "DejaVu" => {
          normal: font_path,
          bold: font_path
        }
      )

      pdf.font "DejaVu"

      pdf.text "УЧЕБНЫЙ СЧЁТ", size: 20, style: :bold
      pdf.move_down 10

      pdf.text "Счёт № #{@order_request.invoice_number}"
      pdf.text "Заявка № #{@order_request.number}"

      pdf.move_down 20

      pdf.text "Плательщик", size: 14, style: :bold

      payer = @order_request.payer

      pdf.text "Наименование: #{payer['name']}"
      pdf.text "ИНН: #{payer['inn']}"
      pdf.text "КПП: #{payer['kpp']}"
      pdf.text "Адрес: #{payer['address']}"

      pdf.move_down 20

      pdf.text "Подобранные товары", size: 14, style: :bold
      pdf.move_down 10

      rows = [
        ["№", "Наименование", "Кол-во", "Цена, руб.", "Сумма, руб."]
      ]

      @order_request.order_items.matched.order(:position_number).each do |item|
        rows << [
          item.position_number.to_s,
          item.client_name,
          item.quantity.to_s("F").sub(/\.0+\z/, ""),
          format("%.2f", item.unit_price_kopecks / 100.0),
          format("%.2f", item.line_total_kopecks)
        ]
      end

      pdf.table(
        rows,
        header: true,
        width: pdf.bounds.width,
        cell_style: {
          size: 8,
          padding: 5
        }
      )

      pdf.move_down 20

      pdf.text(
        "Итого: #{format('%.2f', @order_request.total_kopecks)} ₽",
        size: 16,
        style: :bold,
        align: :right
      )

      pdf.move_down 20

      pdf.text(
        "ВНИМАНИЕ: Учебный счёт. Не предназначен для реальной оплаты.",
        size: 10,
        style: :bold
      )
    end.render
  end
end
