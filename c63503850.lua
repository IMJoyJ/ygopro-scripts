--ブルートエンフォーサー
-- 效果：
-- 效果怪兽2只
-- 这个卡名的效果1回合只能使用1次。
-- ①：丢弃1张手卡，以对方场上1张表侧表示的卡为对象才能发动。对方可以把原本种类（怪兽·魔法·陷阱）和那张表侧表示的卡相同的1张卡从手卡丢弃让这个效果无效。没丢弃的场合，作为对象的表侧表示的卡破坏。
function c63503850.initial_effect(c)
	c:EnableReviveLimit()
	-- 连接召唤素材要求：效果怪兽2只
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2,2)
	-- 这个卡名的效果1回合只能使用1次。①：丢弃1张手卡，以对方场上1张表侧表示的卡为对象才能发动。对方可以把原本种类（怪兽·魔法·陷阱）和那张表侧表示的卡相同的1张卡从手卡丢弃让这个效果无效。没丢弃的场合，作为对象的表侧表示的卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(63503850,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,63503850)
	e1:SetCost(c63503850.descost)
	e1:SetTarget(c63503850.destg)
	e1:SetOperation(c63503850.desop)
	c:RegisterEffect(e1)
end
-- ①效果的发动代价：确认并丢弃自己1张手卡
function c63503850.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查时确认自己手卡存在至少1张可丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 作为代价丢弃自己1张手卡
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- ①效果的目标处理：选择对方场上1张表侧表示的卡为对象并声明破坏操作信息
function c63503850.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and chkc:IsFaceup() end
	-- 发动检查时确认对方场上存在至少1张可成为对象的表侧表示的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 提示玩家自己选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家自己从对方场上选择1张表侧表示的卡作为对象
	local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的操作信息：破坏选中的1张卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 对方弃牌过滤函数：种类与指定原本种类相同且可被效果丢弃
function c63503850.cfilter(c,typ)
	return c:IsType(typ) and c:IsDiscardable(REASON_EFFECT)
end
-- ①效果的处理函数：若本效果可被无效，让对方选择是否丢弃原本种类相同的1张手卡来无效本效果；否则破坏对象卡
function c63503850.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsFacedown() then return end
	-- 检查当前连锁的效果是否可以被无效
	if Duel.IsChainDisablable(0) then
		local typ=bit.band(tc:GetOriginalType(),0x7)
		local sel=1
		-- 提示对方玩家是否丢弃原本种类相同的手卡以无效此效果
		Duel.Hint(HINT_SELECTMSG,1-tp,aux.Stringid(63503850,1))  --"是否丢弃原本种类相同的卡？"
		-- 检查对方手卡中是否存在符合原本种类要求且可丢弃的卡
		if Duel.IsExistingMatchingCard(c63503850.cfilter,tp,0,LOCATION_HAND,1,nil,typ) then
			-- 若对方有可丢弃的卡，让对方在「是」与「否」之间选择
			sel=Duel.SelectOption(1-tp,1213,1214)
		else
			-- 若对方没有可丢弃的卡，仅提供「否」选项并偏移结果
			sel=Duel.SelectOption(1-tp,1214)+1
		end
		if sel==0 then
			-- 对方选择丢弃时，以效果原因丢弃1张原本种类相同的手卡（说明：静态分析 YGO316 提示 e1 的 SetCategory 未含 CATEGORY_HANDES；此处属效果处理中对方自选是否丢弃以无效本效果的分支，且 destg 中也未声明 CATEGORY_HANDES 操作信息，YGOPro 脚本对这类对方自选规避弃牌通常仅声明主效果 CATEGORY_DESTROY 以避免误触发针对弃牌效果的连锁，若严格按 REASON_EFFECT+REASON_DISCARD 语义看则缺少 CATEGORY_HANDES）
			Duel.DiscardHand(1-tp,c63503850.cfilter,1,1,REASON_EFFECT+REASON_DISCARD,nil,typ)
			-- 使当前连锁（本卡①效果）无效
			Duel.NegateEffect(0)
			return
		end
	end
	if tc:IsRelateToEffect(e) then
		-- 若对方未丢弃手卡且对象仍与效果有关联，则将其破坏
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
