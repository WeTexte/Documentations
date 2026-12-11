const bcrypt = require('bcrypt');

module.exports = {
  up: async (queryInterface, Sequelize) => {
    return queryInterface.bulkInsert('user', [
      {
        id: 1,
        userName: "gabe",
        pseudo: 'gabe newell',
        profilePicturePath: 'john.png',
        uuid: Sequelize.UUIDV4,
        password: await bcrypt.hash('STEAM!', 10),
      },
      {
        id: 2,
        userName: "mathis",
        pseudo: 'PD',
        profilePicturePath: 'truc.png',
        uuid: Sequelize.UUIDV4,
        password: await bcrypt.hash('mac', 10),
      },
    ]);
  },

  down: async (queryInterface, Sequelize) => {
    return queryInterface.bulkDelete('user', null, {});
  },
};
