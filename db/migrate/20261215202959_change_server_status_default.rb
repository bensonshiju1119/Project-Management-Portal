class ChangeServerStatusDefault < ActiveRecord::Migration[7.0]
  def change
    change_column_default :servers, :status, from: 0, to: 2
  end
end