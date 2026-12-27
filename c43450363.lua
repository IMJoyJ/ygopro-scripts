--R.B.ラスト・スタンド
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：同名卡不在自己场上存在的1只「反叛曲机器人」怪兽从自己的卡组·额外卡组·墓地特殊召唤。这张卡的发动后，直到回合结束时自己不是攻击力1500以下的机械族怪兽不能从额外卡组特殊召唤。
-- ②：自己场上的「反叛曲机器人」怪兽为对象的魔法·陷阱·怪兽的效果由对方发动时，把墓地的这张卡除外才能发动。那个效果无效。
local s,id,o=GetID()
-- 注册本卡的两个效果：e1为发动时从卡组·额外卡组·墓地特召「反叛曲机器人」怪兽并施加额外特召自肃；e2为对方以自己场上「反叛曲机器人」怪兽为对象发动效果时把墓地的这张卡除外来无效该效果，且①②共用同一个卡名1回合1次计数
function s.initial_effect(c)
	-- ①：同名卡不在自己场上存在的1只「反叛曲机器人」怪兽从自己的卡组·额外卡组·墓地特殊召唤。（与②共用1回合1次使用限制）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：自己场上的「反叛曲机器人」怪兽为对象的魔法·陷阱·怪兽的效果由对方发动时，把墓地的这张卡除外才能发动。那个效果无效。（与①共用1回合1次使用限制）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"效果无效"
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.discon)
	-- 使用通用代价aux.bfgcost：检查墓地的这张卡是否可作为代价除外并将其除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
end
-- 过滤可特殊召唤的「反叛曲机器人」（0x1cf）怪兽：自己场上不存在其同名表侧表示卡，且目标区域有对应空位（卡组/墓地看主要怪兽区，额外卡组看GetLocationCountFromEx）
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1cf) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己场上不存在与c同名的表侧表示卡
		and not Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceup,Card.IsCode),tp,LOCATION_ONFIELD,0,1,nil,c:GetCode())
		-- 若c位于卡组或墓地，检查自己主要怪兽区是否有空位
		and (c:IsLocation(LOCATION_DECK+LOCATION_GRAVE) and Duel.GetMZoneCount(tp)>0
			-- 若c位于额外卡组，检查自己是否有可用于特殊召唤c的额外怪兽区/连接端空位
			or c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
end
-- ①效果目标函数：检查卡组·额外卡组·墓地是否存在符合条件的「反叛曲机器人」怪兽并登记特殊召唤操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认卡组·额外卡组·墓地存在至少1只符合spfilter的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 设置当前连锁的特殊召唤操作信息，位置为自己卡组·额外卡组·墓地，数量1
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_EXTRA)
end
-- ①效果处理函数：选择1只符合条件的「反叛曲机器人」怪兽（受王家长眠之谷影响过滤）特殊召唤，并在发动处理时为自己注册直到回合结束时的额外卡组特殊召唤限制
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家tp选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从卡组·额外卡组·墓地选择1只符合spfilter且不受王家长眠之谷影响的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_EXTRA,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 以表侧表示将选中的怪兽特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 这张卡的发动后，直到回合结束时自己不是攻击力1500以下的机械族怪兽不能从额外卡组特殊召唤。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetReset(RESET_PHASE+PHASE_END)
		e1:SetTargetRange(1,0)
		e1:SetTarget(s.splimit)
		-- 将额外卡组特殊召唤限制效果e1注册给玩家tp（持续至回合结束）
		Duel.RegisterEffect(e1,tp)
	end
end
-- 额外卡组特殊召唤限制函数：禁止从额外卡组特殊召唤“不是原本攻击力0~1500的机械族”怪兽（注：GetTextAttack()>=0排除了原本攻击力为?即-2的怪兽）
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not (c:IsRace(RACE_MACHINE) and c:GetTextAttack()>=0 and c:GetTextAttack()<=1500)
end
-- 过滤被选为对象的自己场上表侧表示「反叛曲机器人」（0x1cf）怪兽
function s.cfilter(c,tp)
	return c:IsSetCard(0x1cf) and c:IsLocation(LOCATION_MZONE)
		and c:IsControler(tp) and c:IsFaceup()
end
-- ②效果发动条件函数：检查对方连锁效果是否为取对象效果且对象包含自己场上表侧表示「反叛曲机器人」怪兽；【真实脚本缺陷】未检查rp==1-tp（漏掉了卡文要求的「由对方发动时」，导致自己发动取己方怪兽为对象的效果时也可连锁无效），且local c=e:GetHandler()为未使用死变量，同时Duel.IsChainNegatable与结算Duel.NegateEffect不匹配
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取连锁ev的全部对象卡
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	if not g then return false end
	local c=e:GetHandler()
	-- 检查连锁ev的发动是否可被无效。【真实脚本缺陷 YGO347】s.discon调用Duel.IsChainNegatable(ev)检查的是发动无效（EFFECT_CANNOT_INACTIVATE），但s.disop执行的是Duel.NegateEffect(ev)（效果无效，检查EFFECT_CANNOT_DISEFFECT），两者判定不一致；正确思路：改用Duel.IsChainDisablable(ev)（若本意是无效效果），且同时应补上rp==1-tp条件检查以符合卡文「由对方发动时」。
	return Duel.IsChainNegatable(ev)
		and g:IsExists(s.cfilter,1,nil,tp)
end
-- ②效果目标函数：返回true并登记连锁eg的效果无效操作信息
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的无效化操作信息，目标为连锁eg的卡（数量1）
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- ②效果处理函数：无效连锁ev的效果
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 执行Duel.NegateEffect(ev)，使连锁ev的效果无效
	Duel.NegateEffect(ev)
end
