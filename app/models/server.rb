require "ipaddr"

class Server < ApplicationRecord
  HOSTNAME_FORMAT = /\A(?=.{1,253}\z)[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?(\.[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)*\z/

  enum :kind,        { physical: 0, virtual_machine: 1, cloud_instance: 2 }
  enum :environment, { development: 0, staging: 1, production: 2 }
  enum :status,      { online: 0, offline: 1, maintenance: 2 }

  has_many :project_servers, dependent: :destroy
  has_many :projects, through: :project_servers

  before_validation :normalize_fields

  validates :name, presence: true, length: { maximum: 80 },
                   uniqueness: { case_sensitive: false }
  validates :hostname, length: { maximum: 253 },
                       format: { with: HOSTNAME_FORMAT,
                                 message: "may only contain letters, numbers, dots and hyphens" },
                       uniqueness: { case_sensitive: false },
                       allow_nil: true
  validates :notes, length: { maximum: 2000 }
  validate :ip_address_is_valid
  validate :hostname_or_ip_present

  def address_label
    [hostname, ip_address].compact.join(" · ").presence || "No address"
  end

  private

  # Blank form fields become nil, so "no hostname" never counts as a duplicate
  def normalize_fields
    self.name       = name.to_s.strip
    self.hostname   = hostname.to_s.strip.downcase.presence
    self.ip_address = ip_address.to_s.strip.downcase.presence
  end

  def ip_address_is_valid
    return if ip_address.blank?

    IPAddr.new(ip_address)
    errors.add(:ip_address, "must be a single address, not a range") if ip_address.include?("/")
  rescue IPAddr::Error
    errors.add(:ip_address, "is not a valid IPv4 or IPv6 address")
  end

  def hostname_or_ip_present
    return if hostname.present? || ip_address.present?

    errors.add(:base, "Enter a hostname, an IP address, or both")
  end
end
