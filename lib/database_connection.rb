require 'sqlite3'
require 'singleton'

class DatabaseConnection
  include Singleton

  attr_reader :db

  def initialize
    @db_path = File.join(File.dirname(__FILE__), '..', 'assets', 'db', 'moliere.db')
    connect
  end

  def connect
    @db = SQLite3::Database.new(@db_path)
    @db.results_as_hash = true
    @db
  end

  def execute(query, params = [])
    @db.execute(query, params)
  end

  def get_first_row(query, params = [])
    @db.get_first_row(query, params)
  end

  def get_first_value(query, params = [])
    @db.get_first_value(query, params)
  end

  def transaction(&block)
    @db.transaction(&block)
  end

  def close
    @db.close if @db
  end

  def self.instance
    @instance ||= new
  end

  def self.db
    instance.db
  end

  def self.execute(query, params = [])
    instance.execute(query, params)
  end

  def self.get_first_row(query, params = [])
    instance.get_first_row(query, params)
  end

  def self.get_first_value(query, params = [])
    instance.get_first_value(query, params)
  end
end