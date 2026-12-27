--SZW－天聖輝狼剣
-- 效果：
-- 这张卡召唤成功时，可以选择自己场上1只当作装备卡使用的名字带有「异热同心武器」的怪兽表侧守备表示特殊召唤。此外，自己的主要阶段时，手卡的这张卡可以当作装备卡使用给自己场上的名字带有「希望皇 霍普」的怪兽装备。装备怪兽战斗破坏对方怪兽送去墓地时，可以选择自己墓地1只名字带有「异热同心武器」的怪兽加入手卡。
function c12927849.initial_effect(c)
	-- 这张卡召唤成功时，可以选择自己场上1只当作装备卡使用的名字带有「异热同心武器」的怪兽表侧守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(12927849,0))  --"特殊召唤"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c12927849.sptg)
	e1:SetOperation(c12927849.spop)
	c:RegisterEffect(e1)
	-- 此外，自己的主要阶段时，手卡的这张卡可以当作装备卡使用给自己场上的名字带有「希望皇 霍普」的怪兽装备。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(12927849,1))  --"装备"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCategory(CATEGORY_EQUIP)
	e2:SetRange(LOCATION_HAND)
	e2:SetTarget(c12927849.eqtg)
	e2:SetOperation(c12927849.eqop)
	c:RegisterEffect(e2)
	-- 装备怪兽战斗破坏对方怪兽送去墓地时，可以选择自己墓地1只名字带有「异热同心武器」的怪兽加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(12927849,2))  --"加入手卡"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_DESTROYING)
	e3:SetRange(LOCATION_SZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCondition(c12927849.thcon)
	e3:SetTarget(c12927849.thtg)
	e3:SetOperation(c12927849.thop)
	c:RegisterEffect(e3)
end
-- ①效果过滤函数：筛选表侧表示、卡名带有「异热同心武器」（0x107e）且能表侧守备表示特殊召唤的卡。
function c12927849.filter(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x107e) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ①效果目标检查函数：确认自己怪兽区有空位且魔陷区存在满足 c12927849.filter 的当作装备卡使用的怪兽。
function c12927849.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) and c12927849.filter(chkc,e,tp) end
	-- 检查自己怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己魔陷区是否存在至少1只满足条件的「异热同心武器」怪兽可取对象。
		and Duel.IsExistingTarget(c12927849.filter,tp,LOCATION_SZONE,0,1,nil,e,tp) end
	-- 向操作玩家 tp 发送选择特殊召唤对象的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家 tp 从自己魔陷区选择1只满足 c12927849.filter 的卡并设为本次连锁的对象。
	local g=Duel.SelectTarget(tp,c12927849.filter,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
	-- 设置本次连锁的操作信息：CATEGORY_SPECIAL_SUMMON，对象为 g，数量1。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果结算函数：若对象卡仍与本效果保持联系，则将其表侧守备表示特殊召唤到自己场上。
function c12927849.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的第1个对象卡 tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象卡 tc 以表侧守备表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
-- ②效果过滤函数：筛选表侧表示且卡名带有「希望皇 霍普」（0x107f）的怪兽。
function c12927849.eqfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x107f)
end
-- ②效果目标检查函数：确认自己魔陷区有空位且自己怪兽区存在满足 c12927849.eqfilter 的可取对象怪兽。
function c12927849.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c12927849.eqfilter(chkc) end
	-- 检查自己魔陷区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己怪兽区是否存在至少1只可取对象的「希望皇 霍普」怪兽。
		and Duel.IsExistingTarget(c12927849.eqfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向操作玩家 tp 发送选择装备对象的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家 tp 从自己怪兽区选择1只满足 c12927849.eqfilter 的怪兽设为本次连锁的对象。
	Duel.SelectTarget(tp,c12927849.eqfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果结算函数：若本卡仍与本效果保持联系，则检查魔陷区空位与对象合法性；不合法则将本卡送去墓地，否则调用 zw_equip_monster 将本卡装备给对象。
function c12927849.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 获取本次连锁的第1个对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	-- 若魔陷区无空位、对象已变成对方控制、变为里侧表示或失去连锁联系，则判定为无法装备。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 无法装备时以效果原因（REASON_EFFECT）将本卡送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	c12927849.zw_equip_monster(c,tp,tc)
end
-- 辅助装备函数：调用 Duel.Equip 将 c 装备给 tc，成功后注册锁定该对象怪兽的 EFFECT_EQUIP_LIMIT 效果。
function c12927849.zw_equip_monster(c,tp,tc)
	-- 将 c 作为 tp 的装备卡装备给 tc，失败则直接返回。
	if not Duel.Equip(tp,c,tc) then return end
	-- 注册单卡 EFFECT_EQUIP_LIMIT 效果（不会被无效，离场等标准事件重置），通过 LabelObject 将装备对象限定为 tc。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c12927849.eqlimit)
	e1:SetLabelObject(tc)
	c:RegisterEffect(e1)
end
-- 装备限制判定函数：仅允许装备给 LabelObject 记录的那只怪兽 tc（未校验控制者是否为 tp）。
function c12927849.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- ③效果发动条件函数：在 EVENT_BATTLE_DESTROYING 时检查战破怪兽的卡片是否为装备怪兽、战斗对象是否为对方怪兽且已送去墓地。
function c12927849.thcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=eg:GetFirst()
	local bc=ec:GetBattleTarget()
	-- 【真实脚本缺陷·YGO398】卡文要求「装备怪兽战斗破坏对方怪兽送去墓地时」，但本卡 eqlimit 未限制控制者，且此处仅检查 ec:IsStatus(STATUS_OPPO_BATTLE)（ocgcore processor.cpp:2953-2956 仅判定双方控制者 pa~=pd）。若装备怪兽之后控制权转移给对方并战斗破坏了我方怪兽，STATUS_OPPO_BATTLE 仍为 true，本效果会错误触发；应补充 ec:IsControler(tp) 或 bc:IsPreviousControler(1-tp) 校验。
	return ec==e:GetHandler():GetEquipTarget() and ec:IsStatus(STATUS_OPPO_BATTLE) and bc:IsLocation(LOCATION_GRAVE) and bc:IsType(TYPE_MONSTER)
end
-- ③效果过滤函数：筛选自己墓地中卡名带有「异热同心武器」（0x107e）、属于怪兽卡且可加入手卡的卡。
function c12927849.thfilter(c)
	return c:IsSetCard(0x107e) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ③效果目标检查函数：检查自己墓地是否存在符合条件的「异热同心武器」怪兽，选择1只设为对象并设置 CATEGORY_TOHAND 操作信息。
function c12927849.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c12927849.thfilter(chkc) end
	-- 检查自己墓地是否存在至少1只满足 c12927849.thfilter 的可取对象怪兽。
	if chk==0 then return Duel.IsExistingTarget(c12927849.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向操作玩家 tp 发送选择要加入手卡的怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家 tp 从自己墓地选择1只满足 c12927849.thfilter 的怪兽并设为对象。
	local g=Duel.SelectTarget(tp,c12927849.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置本次连锁的操作信息：CATEGORY_TOHAND，对象为 g，数量1。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ③效果结算函数：若对象怪兽仍与本效果保持联系，则将其加入手卡并向对方展示确认。
function c12927849.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的第1个对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因（REASON_EFFECT）将对象怪兽 tc 加入持有者手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 向对方玩家（1-tp）公开展示加入手卡的怪兽 tc。
		Duel.ConfirmCards(1-tp,tc)
	end
end
