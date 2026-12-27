--ドラグニティナイト－ゴルムファバル
-- 效果：
-- 「龙骑兵团」调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡同调召唤成功时，以自己墓地1只「龙骑兵团」调整为对象才能发动。那只怪兽当作装备卡使用给这张卡装备。
-- ②：把给这张卡装备的自己场上1张装备卡送去墓地，以对方墓地最多2张卡为对象才能发动。那些卡除外。这个效果在对方回合也能发动。
function c36556781.initial_effect(c)
	-- 指定同调召唤素材：1只「龙骑兵团」(0x29)调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x29),aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：这张卡同调召唤成功时，以自己墓地1只「龙骑兵团」调整为对象才能发动。那只怪兽当作装备卡使用给这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(36556781,0))
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,36556781)
	e1:SetCondition(c36556781.eqcon)
	e1:SetTarget(c36556781.eqtg)
	e1:SetOperation(c36556781.eqop)
	c:RegisterEffect(e1)
	-- ②：把给这张卡装备的自己场上1张装备卡送去墓地，以对方墓地最多2张卡为对象才能发动。那些卡除外。这个效果在对方回合也能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(36556781,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,36556782)
	e2:SetCost(c36556781.rmcost)
	-- 【真实脚本缺陷·YGO301/YGO402】rmtg调用了Duel.IsExistingTarget/Duel.SelectTarget且rmop读取CHAININFO_TARGET_CARDS，但e2未设置e2:SetProperty(EFFECT_FLAG_CARD_TARGET)，导致引擎不将其视为取对象效果，影响对象转移、取对象抗性等规则交互；同时e2也缺少e2:SetCategory(CATEGORY_REMOVE)，应一并补全
	e2:SetTarget(c36556781.rmtg)
	e2:SetOperation(c36556781.rmop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：自身必须是通过同调召唤（SUMMON_TYPE_SYNCHRO）出场的场合
function c36556781.eqcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- 过滤条件：卡名含「龙骑兵团」(0x29)、属于调整（TYPE_TUNER）且未处于禁止装备状态的卡
function c36556781.eqfilter(c)
	return c:IsSetCard(0x29) and c:IsType(TYPE_TUNER) and not c:IsForbidden()
end
-- ①效果的目标函数：校验魔法与陷阱区空位及墓地对象，选择自己墓地1只「龙骑兵团」调整作为对象
function c36556781.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c36556781.eqfilter(chkc) end
	-- 发动前校验（chk==0）之一：自己魔法与陷阱区是否至少有1个空位用于放置装备卡
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动前校验（chk==0）之二：自己墓地是否存在至少1只可成为对象的「龙骑兵团」调整
		and Duel.IsExistingTarget(c36556781.eqfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向发动玩家tp发送提示消息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家tp从自己墓地选择1只「龙骑兵团」调整作为对象
	local g=Duel.SelectTarget(tp,c36556781.eqfilter,tp,LOCATION_GRAVE,0,1,1,nil)
end
-- ①效果的处理函数：若双方仍与本效果相关联且自身表侧表示，则将对象怪兽作为装备卡装备给自身并赋予装备限制效果
function c36556781.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本连锁的唯一对象卡片
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 将对象怪兽tc作为装备卡装备给自身c（保持不翻转表示形式），若装备失败则中止处理
		if not Duel.Equip(tp,tc,c,false) then return end
		-- 那只怪兽当作装备卡使用给这张卡装备（注册EFFECT_EQUIP_LIMIT将装备对象限定为自身）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c36556781.eqlimit)
		tc:RegisterEffect(e1)
	end
end
-- 装备限制判定函数：仅允许装备给赋予该效果的Owner（即碧枪龙骑士自身）
function c36556781.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 代价过滤条件：当前控制者为tp且可作为代价送去墓地的装备卡
function c36556781.costfilter(c,tp)
	return c:IsControler(tp) and c:IsAbleToGraveAsCost()
end
-- ②效果的代价函数：校验自身是否装备有可送墓的我方装备卡，选择1张作为代价送去墓地
function c36556781.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetEquipGroup():IsExists(c36556781.costfilter,1,nil,tp) end
	-- 向发动玩家tp发送提示消息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local g=e:GetHandler():GetEquipGroup():FilterSelect(tp,c36556781.costfilter,1,1,nil,tp)
	-- 将选中的装备卡作为代价（REASON_COST）送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 【真实脚本缺陷·拼写错误】第71行if chkc分支误写成chk:IsAbleToRemove()（chk为整数而非卡片chkc），发生对象转移校验时会直接触发Lua运行时报错；应修正为chkc:IsAbleToRemove()
function c36556781.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_GRAVE) and chk:IsAbleToRemove() end
	-- 发动前校验（chk==0）：对方墓地是否存在至少1张可被除外的卡作为对象
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil) end
	-- 向发动玩家tp发送提示消息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家tp从对方墓地选择1~2张可除外的卡作为对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,2,nil)
	-- 设置操作信息：预计除外所选的对象卡组g（数量为#g）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,#g,0,0)
end
-- ②效果的处理函数：筛选出仍与本效果保持关联的对象卡，并将其全部表侧除外
function c36556781.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁发动时指定的所有对象卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(Card.IsRelateToEffect,nil,e)
	-- 【真实脚本缺陷·YGO402】Operation以REASON_EFFECT表侧除外sg，但效果e2未调用e2:SetCategory(CATEGORY_REMOVE)，会影响基于Effect.GetCategory的连锁检测与AI判断；应在e2注册时补上e2:SetCategory(CATEGORY_REMOVE)
	Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
end
