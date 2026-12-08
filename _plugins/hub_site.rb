# frozen_string_literal: true
# 우아사찰 시군구 페이지 설정 (종류 구분 없음)
require_relative 'hub_common'

module WooaHubSite
  class Generator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      raw = site.data['temples']
      return unless raw&.any?

      items = raw.map do |t|
        text = t['overview'].to_s.gsub(/<[^>]+>/, ' ').gsub(/\s+/, ' ').strip
        { name: t['templeName'], url: "/temple/#{t['slug']}/", sido: t['region'], sido_slug: t['regionSlug'],
          city: t['city'].to_s, cat: '사찰', cat_slug: 'temple', addr: t['address'], phone: t['phone'],
          lat: t['lat'], lng: t['lng'], extra: text.empty? ? '' : "#{text[0, 200]}…", raw: t }
      end

      builder = WooaHub::Builder.new(site, items, conf)
      n = builder.build
      WooaHub.link_regions(site, items, builder, 'region')
      Jekyll.logger.info 'HubGenerator:', "시군구 페이지 #{n}개"
    end

    private

    def conf
      {
        noun: '사찰',
        cat_label: '종류',
        no_combo: true,
        source: '한국관광공사 관광정보 기준입니다. 참배·템플스테이·주차 이용은 방문 전에 사찰에 확인하세요.',
        stats: method(:stats),
        sigungu_faq: method(:sigungu_faq),
        combo_faq: ->(*) { [] }
      }
    end

    def stats(list)
      lines = []
      parking = list.select { |i| i[:raw]['parking'].to_s =~ /가능|있음/ }
      lines << "주차가 가능하다고 안내된 곳: #{parking.map { |i| i[:name] }.first(5).join(', ')}#{parking.size > 5 ? " 등 #{parking.size}곳" : ''}" unless parking.empty?
      open = list.select { |i| i[:raw]['usetime'].to_s.include?('상시') }
      lines << "상시 개방으로 안내된 곳: #{open.size}곳" unless open.empty?
      return '' if lines.empty?

      %(<ul class="hub-facts">#{lines.map { |l| "<li>#{WooaHub.h(l)}</li>" }.join}</ul>)
    end

    def sigungu_faq(_sido, city, list, _cats)
      [
        ["#{city}에는 어떤 사찰이 있나요?", "#{list.first(8).map { |i| i[:name] }.join(', ')}#{list.size > 8 ? ' 등' : ''} #{list.size}곳이 등록돼 있습니다."],
        ['입장료가 있나요?', '사찰마다 다릅니다. 문화재 관람료나 주차료가 있는 곳도 있으니 방문 전에 확인하세요.'],
        ['사찰 방문 예절은?', '법당에서는 조용히 하고 모자를 벗으며, 촬영이 금지된 곳에서는 사진을 찍지 않습니다.']
      ]
    end
  end
end
