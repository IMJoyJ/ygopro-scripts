--オッドアイズ・ボルテックス・ドラゴン
-- 效果：
-- 「异色眼」怪兽＋灵摆怪兽
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡特殊召唤时，以对方场上1只表侧攻击表示怪兽为对象才能发动。那只怪兽回到手卡。
-- ②：这张卡以外的怪兽的效果·魔法·陷阱卡发动时才能发动。从自己的额外卡组（表侧）让1只灵摆怪兽回到卡组，那个发动无效并破坏。
function c53262004.initial_effect(c)
	c:EnableReviveLimit()
	-- 注册融合召唤素材手续：「异色眼」怪兽＋灵摆怪兽
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x99),aux.FilterBoolFunction(Card.IsFusionType,TYPE_PENDULUM),true)
	-- ①：这张卡特殊召唤时，以对方场上1只表侧攻击表示怪兽为对象才能发动。那只怪兽回到手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,53262004)
	e1:SetTarget(c53262004.thtg)
	e1:SetOperation(c53262004.thop)
	c:RegisterEffect(e1)
	-- ②：这张卡以外的怪兽的效果·魔法·陷阱卡发动时才能发动。从自己的额外卡组（表侧）让1只灵摆怪兽回到卡组，那个发动无效并破坏。【缺陷/YGO402】效果 e2 的 SetCategory 未包含 CATEGORY_TODECK，详见第66行注释。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,53262005)
	e2:SetCondition(c53262004.discon)
	e2:SetTarget(c53262004.distg)
	e2:SetOperation(c53262004.disop)
	c:RegisterEffect(e2)
end
-- ①效果过滤条件：表侧攻击表示且可以回到手卡的怪兽
function c53262004.filter(c)
	return c:IsPosition(POS_FACEUP_ATTACK) and c:IsAbleToHand()
end
-- ①效果的取对象函数：选择对方场上1只表侧攻击表示怪兽为对象并登记回手卡操作信息
function c53262004.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c53262004.filter(chkc) end
	-- 检查对方场上是否存在至少1只表侧攻击表示且可回到手卡的怪兽
	if chk==0 then return Duel.IsExistingTarget(c53262004.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己提示「请选择要返回手牌的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 选择对方场上1只表侧攻击表示怪兽作为对象
	local g=Duel.SelectTarget(tp,c53262004.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 登记当前连锁的操作信息：预计将选中的怪兽返回手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ①效果的处理函数：若对象仍与效果关联，则将其返回手卡
function c53262004.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第1张对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽作为效果返回手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- ②效果的发动条件函数：这张卡以外的怪兽效果或魔法·陷阱卡的发动，自身未被战斗破坏确定，且该连锁的发动可以被无效
function c53262004.discon(e,tp,eg,ep,ev,re,r,rp)
	return re:GetHandler()~=e:GetHandler() and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
		-- 检查触发效果是否为怪兽效果或魔法·陷阱卡的发动，且该连锁可以被无效
		and (re:IsActiveType(TYPE_MONSTER) or re:IsHasType(EFFECT_TYPE_ACTIVATE)) and Duel.IsChainNegatable(ev)
end
-- ②效果的过滤条件：额外卡组表侧表示的灵摆怪兽且可以返回卡组
function c53262004.disfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsAbleToDeck()
end
-- ②效果的目标检查函数：确认自己额外卡组有表侧灵摆怪兽，并登记回卡组、无效发动及破坏操作信息
function c53262004.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己额外卡组是否存在至少1只表侧表示且可返回卡组的灵摆怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c53262004.disfilter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 登记当前连锁的操作信息：预计从自己额外卡组把1张卡返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_EXTRA)
	-- 登记当前连锁的操作信息：预计使触发连锁的发动无效
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若发动的卡可被破坏且与该连锁关联，则登记预计将其破坏的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ②效果的处理函数：从自己额外卡组选1只表侧灵摆怪兽洗回卡组，成功后使触发的发动无效并破坏
function c53262004.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己提示「请选择要返回卡组的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己额外卡组选择1只表侧表示的灵摆怪兽
	local g=Duel.SelectMatchingCard(tp,c53262004.disfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	-- 播放选中该灵摆怪兽的提示动画
	Duel.HintSelection(g)
	-- 将选中的额外卡组表侧灵摆怪兽洗回卡组；【真实缺陷/YGO402】所属效果 e2 的 e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY) 漏掉了 CATEGORY_TODECK（尽管 distg 已设置 CATEGORY_TODECK 的 OperationInfo）。回卡组是该效果结算的必要部分，漏设会导致 Effect.IsHasCategory(CATEGORY_TODECK) 返回 false，影响依赖效果分类的判定，应改为 CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_TODECK。
	if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
		-- 若返回卡组成功，则使该连锁的发动无效，并检查触发卡是否仍与原效果关联
		if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
			-- 将发动被无效的卡作为效果破坏
			Duel.Destroy(eg,REASON_EFFECT)
		end
	end
end
