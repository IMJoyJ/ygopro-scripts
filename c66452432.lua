--ヴァレルシュラウド・ドラゴン
-- 效果：
-- 效果怪兽3只以上
-- ①：对方不能把场上的这张卡解放。
-- ②：1回合1次，自己·对方的主要阶段，以自己场上1只「弹丸」怪兽为对象才能发动（对方不能对应这个发动把卡的效果发动）。对方场上1张表侧表示卡的效果无效。那之后，作为对象的怪兽破坏。
-- ③：只在这张卡表侧表示存在才有1次，自己·对方的战斗阶段开始时才能发动。从额外卡组把1只连接4以下的「枪管」连接怪兽特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册连接召唤手续、苏生限制以及①②③三个效果
function s.initial_effect(c)
	-- 连接召唤手续：需要效果怪兽 3 只以上作为连接素材
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),3)
	c:EnableReviveLimit()
	-- ①：对方不能把场上的这张卡解放。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_RELEASE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,1)
	e1:SetTarget(s.rellimit)
	c:RegisterEffect(e1)
	-- ②：1回合1次，自己·对方的主要阶段，以自己场上1只「弹丸」怪兽为对象才能发动（对方不能对应这个发动把卡的效果发动）。对方场上1张表侧表示卡的效果无效。那之后，作为对象的怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"无效并破坏"
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetHintTiming(0,TIMING_MAIN_END)
	e2:SetCondition(s.discon)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
	-- ③：只在这张卡表侧表示存在才有1次，自己·对方的战斗阶段开始时才能发动。从额外卡组把1只连接4以下的「枪管」连接怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_BATTLE_START)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_NO_TURN_RESET)
	e3:SetCountLimit(1)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- 解放限制过滤函数：限制对方不能解放的对象仅为这张卡自身（e:GetHandler()）
function s.rellimit(e,c,tp)
	return c==e:GetHandler()
end
-- ②效果发动条件：当前处于主要阶段（自己或对方回合均可）
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否为主要阶段（主阶段 1 或主阶段 2）
	return Duel.IsMainPhase()
end
-- 对象过滤函数：检查卡片是否为自己场上表侧表示的「弹丸」（0x102）卡
function s.desfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x102)
end
-- ②效果对象选择与发动准备：检查对方场上存在可被无效的卡、自己场上存在可成为对象的「弹丸」怪兽，选择对象、登记操作信息并设置对方不能对应连锁
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取对方场上所有符合 aux.NegateAnyFilter（表侧且可被无效）的卡片组 sg
	local sg=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
	-- 【真实脚本缺陷 YGO304】对象转移校验 if chkc then 缺少单侧控制者限定 chkc:IsControler(tp)，与同函数中单侧 Duel.IsExistingTarget/SelectTarget（tp,LOCATION_MZONE,0）矛盾；若触发对象转移校验，将错误允许选择对方场上的表侧「弹丸」怪兽。应改为 chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.desfilter(chkc)。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.desfilter(chkc) end
	-- 发动条件检查：对方场上至少有 1 张可被无效的表侧卡，且自己怪兽区存在至少 1 只可成为对象的表侧「弹丸」怪兽
	if chk==0 then return sg:GetCount()>0 and Duel.IsExistingTarget(s.desfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向玩家 tp 发送选择提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家 tp 从自己怪兽区选择 1 只表侧表示的「弹丸」怪兽作为对象
	local g=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记破坏操作信息：预计破坏刚刚选为对象的怪兽 g（1 张）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 登记无效操作信息：预计无效对方场上可被无效的卡组 sg 中的 1 张
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,sg,1,0,0)
	-- 设置连锁限制：调用 s.chainlm 禁止对方对应这个发动把卡的效果发动
	Duel.SetChainLimit(s.chainlm)
end
-- 连锁限制回调：仅允许与效果发动者 tp 相同的玩家（tp==ep）进行连锁，即对方不能连锁
function s.chainlm(e,ep,tp)
	return tp==ep
end
-- ②效果处理函数：从对方场上选 1 张表侧表示卡使其效果无效（若是陷阱怪兽同时附带无效陷阱怪兽效果），那之后破坏作为对象的怪兽
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选为对象的「弹丸」怪兽 tc
	local tc=Duel.GetFirstTarget()
	-- 处理时重新获取对方场上所有当前可被无效的表侧表示卡片组 sg
	local sg=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
	if sg:GetCount()>0 then
		-- 向玩家 tp 发送选择提示：请选择要无效的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
		local tg=sg:Select(tp,1,1,nil)
		-- 对选中的卡 tg 显示被选择提示动画
		Duel.HintSelection(tg)
		local sc=tg:GetFirst()
		if not sc:IsCanBeDisabledByEffect(e) then return end
		-- 使与卡片 sc 有关的已发动连锁效果无效化（表侧变里侧等重置）
		Duel.NegateRelatedChain(sc,RESET_TURN_SET)
		-- 对方场上1张表侧表示卡的效果无效。（为 sc 注册不可被无效的 EFFECT_DISABLE 效果，持续到离开场上或变里侧）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		sc:RegisterEffect(e2)
		local e3=e2:Clone()
		e3:SetCode(EFFECT_DISABLE_EFFECT)
		e3:SetValue(RESET_TURN_SET)
		sc:RegisterEffect(e3)
		if sc:IsType(TYPE_TRAPMONSTER) then
			local e4=e2:Clone()
			e4:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			sc:RegisterEffect(e4)
		end
		-- 立即刷新卡片 sc 在场上的无效状态
		Duel.AdjustInstantly(sc)
		if tc:IsRelateToChain() and tc:IsType(TYPE_MONSTER) then
			-- 插入处理断点，使「效果无效」与随后的「破坏」视为不同时处理
			Duel.BreakEffect()
			-- 将仍与连锁有联系的对象怪兽 tc 以效果破坏
			Duel.Destroy(tc,REASON_EFFECT)
		end
	end
end
-- ③效果特召过滤函数：检查卡片是否为连接 4 以下的「枪管」（0x10f）连接怪兽，且能从额外卡组特殊召唤并有可用格子
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x10f) and c:IsType(TYPE_LINK) and c:IsLinkBelow(4)
		-- 检查怪兽 c 是否能以当前效果 e 正常特殊召唤，且额外卡组出场的可用格子数大于 0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ③效果发动准备：检查额外卡组是否存在符合条件的目标，打上客户端提示标记并登记特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己额外卡组中是否存在至少 1 只可特殊召唤的连接 4 以下「枪管」连接怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	e:GetHandler():RegisterFlagEffect(0,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))  --"已发动过③的效果"
	-- 登记特殊召唤操作信息：预计从自己额外卡组特殊召唤 1 只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ③效果处理函数：从额外卡组选择 1 只符合条件的「枪管」连接怪兽并表侧表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家 tp 发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家 tp 从自己额外卡组选择 1 只连接 4 以下的「枪管」连接怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if not tc then return end
	-- 将选中的怪兽 tc 以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
end
