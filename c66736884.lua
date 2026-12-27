--空牙団の船匠 キール
-- 效果：
-- 种族不同的怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡连接召唤的场合才能发动。从卡组把1张「空牙团」魔法·陷阱卡或「飞龙艇-幻舵拉」在自己场上盖放。这个回合，自己不是「空牙团」怪兽不能特殊召唤。
-- ②：对方回合才能发动。墓地的这张卡除外，从手卡把1只「空牙团」怪兽特殊召唤。那之后，场上的原本攻击力最高的怪兽在对方场上存在的场合，可以让另1只特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：记述关联卡名「飞龙艇-幻舵拉」，注册苏生限制、连接召唤手续以及①②两个效果
function s.initial_effect(c)
	-- 登记卡名关联信息：记录卡面提及的「飞龙艇-幻舵拉」（64400161）
	aux.AddCodeList(c,64400161)
	c:EnableReviveLimit()
	-- 连接召唤手续：需要 2 只种族不同的怪兽作为连接素材
	aux.AddLinkProcedure(c,nil,2,2,s.lcheck)
	-- ①：这张卡连接召唤的场合才能发动。从卡组把1张「空牙团」魔法·陷阱卡或「飞龙艇-幻舵拉」在自己场上盖放。这个回合，自己不是「空牙团」怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"盖放"
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.setcon)
	e1:SetTarget(s.settg)
	e1:SetOperation(s.setop)
	c:RegisterEffect(e1)
	-- ②：对方回合才能发动。墓地的这张卡除外，从手卡把1只「空牙团」怪兽特殊召唤。那之后，场上的原本攻击力最高的怪兽在对方场上存在的场合，可以让另1只特殊召唤。（注意：真实缺陷 YGO402，e2:SetCategory 漏写 CATEGORY_REMOVE，而 sptg 已登记 CATEGORY_REMOVE 的操作信息）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCountLimit(1,id+o)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 连接素材组检查函数：要求所选的 2 只素材怪兽不存在共同种族
function s.lcheck(g,lc)
	-- 利用 aux.SameValueCheck 判断素材组是否存在相同种族并取反，即所有素材种族各不相同
	return not aux.SameValueCheck(g,Card.GetLinkRace)
end
-- ①效果发动条件：检查这张卡是否为连接召唤成功
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- ①效果盖放过滤函数：检查卡片是否为「空牙团」（0x114）魔陷或「飞龙艇-幻舵拉」（64400161），且当前可被盖放
function s.setfilter(c)
	return (c:IsSetCard(0x114) and c:IsType(TYPE_SPELL+TYPE_TRAP) or c:IsCode(64400161))
		and c:IsSSetable()
end
-- ①效果发动准备：检查卡组中是否存在符合条件的、可盖放的卡
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少 1 张可盖放的「空牙团」魔陷或「飞龙艇-幻舵拉」
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
-- ①效果处理函数：从卡组选 1 张目标卡盖放到自己场上，并注册本回合只能特殊召唤「空牙团」怪兽的限制
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家 tp 发送选择提示：请选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家 tp 从自己卡组选择 1 张可盖放的「空牙团」魔陷或「飞龙艇-幻舵拉」
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡片盖放到玩家 tp 场上
		Duel.SSet(tp,g:GetFirst())
	end
	-- 这个回合，自己不是「空牙团」怪兽不能特殊召唤。（为玩家 tp 注册持续到回合结束时的特殊召唤限制效果，仅允许特召「空牙团」怪兽）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向玩家 tp 注册持续到回合结束时的特殊召唤限制效果
	Duel.RegisterEffect(e1,tp)
end
-- 特召限制过滤函数：禁止特殊召唤卡名不带「空牙团」（0x114）的怪兽
function s.splimit(e,c)
	return not c:IsSetCard(0x114)
end
-- ②效果发动条件：当前处于对方回合
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否不是自己（tp）
	return Duel.GetTurnPlayer()~=tp
end
-- ②效果特召过滤函数：检查卡片是否为「空牙团」（0x114）怪兽且能以当前效果正常特殊召唤
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x114) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果发动准备：检查此卡能否除外、自己怪兽区有空位且手卡有可特殊召唤的「空牙团」怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemove()
		-- 检查自己怪兽区可用空格数大于 0
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡中是否存在至少 1 只可特殊召唤的「空牙团」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记除外操作信息：预计将墓地的这张卡自身除外 1 张
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,c,1,0,0)
	-- 登记特殊召唤操作信息：预计从自己手卡特殊召唤 1 只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ②效果处理函数：除外墓地的此卡并从手卡特召 1 只「空牙团」怪兽；若场上原本攻击力最高的怪兽在对方场上，可再从手卡特召 1 只
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToChain() then return end
	-- 将墓地的这张卡按效果表侧除外，失败则结束处理。【真实脚本缺陷 YGO402】效果 e2 的 SetCategory 仅设置了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_REMOVE（而 sptg 第 78 行已登记了 CATEGORY_REMOVE 操作信息），应改为 CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON。
	if Duel.Remove(c,POS_FACEUP,REASON_EFFECT)==0 then return end
	-- 检查处理时自己怪兽区是否仍有空位，没有则结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家 tp 发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家 tp 从手卡选择 1 只可特殊召唤的「空牙团」怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	-- 将选中的怪兽以表侧表示特殊召唤到自己场上，并确认特殊召唤成功
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 立刻刷新场地状态，以便准确获取后续场上怪兽的原本攻击力最大值
		Duel.AdjustAll()
		-- 获取双方场上所有表侧表示怪兽组成的卡片组 ag
		local ag=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		local tg=ag:GetMaxGroup(Card.GetBaseAttack)
		if tg:IsExists(Card.IsControler,1,nil,1-tp)
			-- 确认自己怪兽区仍有空位可供追加特殊召唤
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 确认自己手卡仍存在可特殊召唤的「空牙团」怪兽
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
			-- 询问玩家 tp 是否再从手卡特殊召唤另 1 只「空牙团」怪兽
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否再特殊召唤？"
			-- 插入处理断点，使前后两次特殊召唤视为不同时处理
			Duel.BreakEffect()
			-- 向玩家 tp 发送选择提示：请选择要特殊召唤的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 让玩家 tp 从手卡再选择 1 只可特殊召唤的「空牙团」怪兽
			local g2=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
			-- 将第二只选中的「空牙团」怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g2,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
