--ネオフレムベル・シャーマン
-- 效果：
-- 自己墓地有名字带有「炎狱」的怪兽3只以上存在，这张卡战斗破坏对方怪兽的场合，选择对方墓地存在的1张卡从游戏中除外。这个效果的发动时对方墓地没有魔法卡存在的场合，再给与对方基本分500分伤害。
function c39761138.initial_effect(c)
	-- 「自己墓地有名字带有「炎狱」的怪兽3只以上存在，这张卡战斗破坏对方怪兽的场合，选择对方墓地存在的1张卡从游戏中除外。这个效果的发动时对方墓地没有魔法卡存在的场合，再给与对方基本分500分伤害。」（另注：第7行 `e1:SetCategory(CATEGORY_REMOVE)` 漏写了 `CATEGORY_DAMAGE`，详见id=15。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(39761138,0))  --"除外"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_BATTLE_DESTROYING)
	e1:SetCondition(c39761138.rmcon)
	e1:SetTarget(c39761138.rmtg)
	e1:SetOperation(c39761138.rmop)
	c:RegisterEffect(e1)
end
-- 定义①效果的发动条件：确认本卡仍与本次战斗相关联、战破的对象是怪兽，且自己墓地存在3只以上「炎狱」怪兽。
function c39761138.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsRelateToBattle() and c:GetBattleTarget():IsType(TYPE_MONSTER)
		-- 检查自己墓地是否存在至少3只卡名含有「炎狱」（0x2c）的怪兽。
		and Duel.IsExistingMatchingCard(Card.IsSetCard,tp,LOCATION_GRAVE,0,3,nil,0x2c)
end
-- 定义①效果的取对象与操作信息处理函数：由于是诱发必发效果，`chk==0` 直接返回true；选择对方墓地1张可除外的卡作为对象，并依发动时对方墓地是否有魔法卡记录Label，无魔法卡时额外登记500点伤害的操作信息。
function c39761138.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and chkc:IsAbleToRemove() end
	if chk==0 then return true end
	-- 向自己玩家发送选择要除外的卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从对方墓地选择1张能够除外的卡并设为本次连锁的对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,1,nil)
	-- 设置操作信息：登记将要除外的对方墓地对象卡。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),0,0)
	-- 检查发动时对方墓地是否存在魔法卡；若存在则将效果Label设为0（后续不造成伤害）。
	if Duel.IsExistingMatchingCard(Card.IsType,tp,0,LOCATION_GRAVE,1,nil,TYPE_SPELL) then e:SetLabel(0)
	else
		e:SetLabel(1)
		-- 对方墓地没有魔法卡时，将Label设为1并登记给予对方500点伤害的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
	end
end
-- 定义①效果的处理函数：重新确认自己墓地仍有3只以上「炎狱」怪兽后，将对象卡表侧除外；若发动时记录的Label为1，则中断效果并给与对方500点伤害。
function c39761138.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次确认自己墓地是否仍有至少3只「炎狱」怪兽（注：原卡文为发动条件而非处理时必须满足，此处写法按特定旧裁定处理）。
	if not Duel.IsExistingMatchingCard(Card.IsSetCard,tp,LOCATION_GRAVE,0,3,nil,0x2c) then return end
	-- 获取本次连锁指定的对方墓地对象卡。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 将对象卡以表侧表示从游戏中除外。
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
		if e:GetLabel()==1 then
			-- 中断当前效果处理，使除外与后续给予伤害视为不同时处理。
			Duel.BreakEffect()
			-- 给予对方500点效果伤害。【真实脚本缺陷 / YGO402】发动型效果 `e1` 在此处调用了 `Duel.Damage` 且第30行已登记 `CATEGORY_DAMAGE` 的 OperationInfo，但第7行 `e1:SetCategory(CATEGORY_REMOVE)` 漏写了 `CATEGORY_DAMAGE`；这会导致依赖 `IsHasCategory(CATEGORY_DAMAGE)` 的效果（如无效伤害效果的判定）无法识别本效果包含伤害处理，应改为 `e1:SetCategory(CATEGORY_REMOVE+CATEGORY_DAMAGE)`。
			Duel.Damage(1-tp,500,REASON_EFFECT)
		end
	end
end
