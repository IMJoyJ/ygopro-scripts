--ミミグル・スライム
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。这张卡从手卡往对方场上里侧守备表示特殊召唤。对方场上的怪兽数量比自己场上的怪兽多的场合，也能作为代替在自己场上表侧表示特殊召唤。
-- ②：这张卡在主要阶段反转的场合发动。以下效果各适用。
-- ●对方可以从自身卡组把1只「迷拟宝箱鬼」怪兽特殊召唤。
-- ●这张卡的控制权移给对方。
local s,id,o=GetID()
-- 初始化卡片效果：注册②效果（主要阶段反转触发，e1）和①效果（自己主要阶段从手卡特殊召唤，e2），对应「这个卡名的①②的效果1回合各能使用1次」
function s.initial_effect(c)
	-- ②：这张卡在主要阶段反转的场合发动。以下效果各适用。●对方可以从自身卡组把1只「迷拟宝箱鬼」怪兽特殊召唤。●这张卡的控制权移给对方。（1回合1次，必发反转效果）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"反转效果"
	e1:SetCategory(CATEGORY_CONTROL+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP+EFFECT_TYPE_TRIGGER_F)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	-- 设置②效果的发动条件为aux.MimighoulFlipCondition，限制仅在自己或对方的主要阶段反转时触发
	e1:SetCondition(aux.MimighoulFlipCondition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- ①：自己主要阶段才能发动。这张卡从手卡往对方场上里侧守备表示特殊召唤。对方场上的怪兽数量比自己场上的怪兽多的场合，也能作为代替在自己场上表侧表示特殊召唤。（1回合1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- ②效果的目标函数：必发效果chk==0恒返回true，并登记自身控制权转移（CATEGORY_CONTROL）及对方卡组特召（CATEGORY_SPECIAL_SUMMON）的操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记CATEGORY_CONTROL操作信息，目标为这张卡自身（1张）
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,e:GetHandler(),1,0,0)
	-- 登记CATEGORY_SPECIAL_SUMMON操作信息，预计从对方（1-tp）卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,1-tp,LOCATION_DECK)
end
-- ②效果的特召过滤函数：筛选「迷拟宝箱鬼」（0x1b7）怪兽且可被指定玩家正常特殊召唤
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1b7) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果处理函数前半段：若对方怪兽区有空位、对方卡组存在符合条件的「迷拟宝箱鬼」怪兽且对方选择是，则让对方从自身卡组特殊召唤1只（注意：第42行Duel.Hint玩家参数误写为tp，存在YGO126缺陷）
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 检查对方（1-tp）的主要怪兽区是否存在可用空位
	if Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		-- 检查对方卡组中是否存在至少1只符合spfilter条件的「迷拟宝箱鬼」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,0,LOCATION_DECK,1,nil,e,1-tp)
		-- 询问对方（1-tp）「是否从卡组特殊召唤？」并等待其选择是或否
		and Duel.SelectYesNo(1-tp,aux.Stringid(id,2)) then  --"是否从卡组特殊召唤？"
		-- 【真实缺陷 / YGO126】此处Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)将「请选择要特殊召唤的卡」提示发送给了控制者/发动者tp，但紧随其后的第43行Duel.SelectMatchingCard(1-tp, ...)实际由对立玩家1-tp操作。在ocgcore（libduel.cpp:3773-3774）中该提示只写入last_select_hint[tp]并发给tp客户端，导致真正需要选卡的1-tp收不到选择提示而tp收到错误提示缓存。正确写法：Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让对方（1-tp）从自身卡组中选择1只符合spfilter条件的「迷拟宝箱鬼」怪兽
		local g=Duel.SelectMatchingCard(1-tp,s.spfilter,tp,0,LOCATION_DECK,1,1,nil,e,1-tp)
		if g:GetCount()>0 then
			-- 将选中的怪兽由对方（1-tp）以表侧表示特殊召唤到对方场上
			Duel.SpecialSummon(g,0,1-tp,1-tp,false,false,POS_FACEUP)
		end
	end
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 中断当前效果处理（使控制权转移与前面的卡组特召视为不同时处理）
		Duel.BreakEffect()
		-- 将这张卡（c）的控制权移交给对方（1-tp）
		Duel.GetControl(c,1-tp)
	end
end
-- ①效果的己方特召判定函数：检查自己场上的怪兽数量是否严格少于对方场上的怪兽数量，且自身可被自己以表侧表示特殊召唤
function s.sspfilter(c,tp,e)
	-- 判定自己怪兽区的怪兽数量是否少于对方怪兽区的怪兽数量
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)<Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
-- ①效果的对方特召判定函数：检查自身是否可被自己以里侧守备表示特殊召唤到对方（1-tp）场上
function s.ospfilter(c,tp,e)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE,1-tp)
end
-- ①效果的目标函数（发动前检查）：满足在自己场上表侧特召（且自己怪兽区有空位）或在对方场上里侧守备特召（且对方怪兽区有空位）之一即可发动
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查是否满足「对方怪兽较多、自己怪兽区有空位且可表侧特召至自己场上」的选项条件
	if chk==0 then return s.sspfilter(c,tp,e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 或检查是否满足「对方怪兽区有空位且可里侧守备特召至对方场上」的选项条件
		or s.ospfilter(c,tp,e) and Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0 end
	-- 登记CATEGORY_SPECIAL_SUMMON操作信息，目标为手卡中的这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：重新判定两侧特召可行性，让发动者从可用选项中选择在自己场上表侧特召或在对方场上里侧守备特召（并向自己确认）；若两边怪兽区均已满则依规则送去墓地
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or (not s.sspfilter(c,tp,e) and not s.ospfilter(c,tp,e)) then return end
	-- 计算处理时是否可在自己场上表侧表示特殊召唤（b1）
	local b1=s.sspfilter(c,tp,e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	-- 计算处理时是否可在对方场上里侧守备表示特殊召唤（b2）
	local b2=s.ospfilter(c,tp,e) and Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
	-- 调用aux.SelectFromOptions让发动者tp从可用选项（b1己方表侧 / b2对方里侧）中选择特殊召唤的目标场地玩家
	local toplayer=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(id,3),tp},  --"在自己场上特殊召唤"
		{b2,aux.Stringid(id,4),1-tp})  --"在对方场上特殊召唤"
	if toplayer==tp then
		-- 将这张卡以表侧表示特殊召唤到自己（toplayer==tp）场上
		Duel.SpecialSummon(c,0,tp,toplayer,false,false,POS_FACEUP)
	elseif toplayer==1-tp then
		-- 将这张卡以里侧守备表示特殊召唤到对方（1-tp）场上
		Duel.SpecialSummon(c,0,tp,1-tp,false,false,POS_FACEDOWN_DEFENSE)
		-- 向发动者tp确认刚才里侧守备表示特殊召唤到对方场上的这张卡
		Duel.ConfirmCards(tp,c)
	else
		-- 若处理时双方的主要怪兽区都已经没有可用空位（无法完成任何一方的特殊召唤）
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 and Duel.GetLocationCount(1-tp,LOCATION_MZONE)<=0 then
			-- 依规则（REASON_RULE）将这张卡送去墓地
			Duel.SendtoGrave(c,REASON_RULE)
		end
	end
end
