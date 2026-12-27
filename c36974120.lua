--竜葬主－ヴィブリアル
-- 效果：
-- ①：怪兽在主要阶段从对方场上送去墓地的场合，可以把以这张卡在哪里存在来对应的以下效果发动（这个卡名的以下效果1回合各能使用1次）。
-- ●手卡：这张卡特殊召唤。
-- ●场上：对方场上1只效果怪兽的攻击力下降1500。这个效果让攻击力变成0的场合，可以再把那只怪兽破坏。
-- ②：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
local s,id,o=GetID()
-- 初始化「龙葬主-葬仪薇薇尔」的卡片效果，注册②的战斗破坏抗性永续效果e1、①的手卡诱发特召效果e2和①的场上诱发降攻/破坏效果e3
function s.initial_effect(c)
	-- ②：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetTarget(s.indtg)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- ①：怪兽在主要阶段从对方场上送去墓地的场合，可以把以这张卡在哪里存在来对应的以下效果发动（这个卡名的以下效果1回合各能使用1次）。●手卡：这张卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- ①：怪兽在主要阶段从对方场上送去墓地的场合，可以把以这张卡在哪里存在来对应的以下效果发动（这个卡名的以下效果1回合各能使用1次）。●场上：对方场上1只效果怪兽的攻击力下降1500。这个效果让攻击力变成0的场合，可以再把那只怪兽破坏。（注：YGO402警告——本效果e3在adop中调用了Duel.Destroy但未设置SetCategory(CATEGORY_DESTROY)也未设对应OperationInfo；虽因破坏属于攻降为0后的可选后续处理在部分脚本中常见省略，但若存在检测CATEGORY_DESTROY的外部效果则无法识别）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.adtg)
	e3:SetOperation(s.adop)
	c:RegisterEffect(e3)
end
-- 永续效果e1的适用对象判定：返回这张卡自身或其正在进行战斗的对方怪兽
function s.indtg(e,c)
	local tc=e:GetHandler()
	return c==tc or c==tc:GetBattleTarget()
end
-- 诱发条件筛选函数：检查送去墓地的卡是否原本位于对方怪兽区域（上一个位置为LOCATION_MZONE且上一个控制者为对方）
function s.cfilter(c,tp)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(1-tp)
end
-- e2/e3共用的发动条件：检查当前是否处于主要阶段1或主要阶段2，且触发事件中存在从对方怪兽区域送去墓地的怪兽
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处的回合阶段
	local ph=Duel.GetCurrentPhase()
	return (ph==PHASE_MAIN1 or ph==PHASE_MAIN2) and eg:IsExists(s.cfilter,1,nil,tp)
end
-- e2的目标处理函数：发动合法性检查，确认自己怪兽区域有空位且这张卡可以从手卡特殊召唤
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区域是否存在可用空格（大于0）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记本次发动的操作信息：将这张卡1张特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- e2的效果处理函数：确认这张卡仍与当前效果保持联系后，将其表侧表示特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡从手卡以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
-- e3的筛选函数：选择表侧表示的效果怪兽
function s.adfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT)
end
-- e3的目标处理函数：发动合法性检查，确认对方场上存在至少1只表侧表示的效果怪兽
function s.adtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方怪兽区域是否存在至少1只表侧表示的效果怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.adfilter,tp,0,LOCATION_MZONE,1,nil) end
end
-- e3的效果处理函数：选择对方场上1只表侧表示效果怪兽并提示选择，使其攻击力下降1500；若该效果使其攻击力从非0变为0，则可询问玩家是否中断处理后将其破坏（注：第81行Duel.Destroy所在效果e3未设置CATEGORY_DESTROY，详见id 4与24说明）
function s.adop(e,tp,eg,ep,ev,re,r,rp)
	-- 设置选择提示信息为“请选择表侧表示的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从对方怪兽区域选择1只表侧表示的效果怪兽（不取对象）
	local g=Duel.SelectMatchingCard(tp,s.adfilter,tp,0,LOCATION_MZONE,1,1,nil)
	if #g>0 then
		-- 手动播放所选怪兽的选定高亮动画
		Duel.HintSelection(g)
		local tc=g:GetFirst()
		local preatk=tc:GetAttack()
		-- 对方场上1只效果怪兽的攻击力下降1500。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-1500)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 判定该怪兽原本攻击力不为0、且适用降攻效果后攻击力变为0，并询问玩家是否将其破坏
		if preatk~=0 and tc:IsAttack(0) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否把那只怪兽破坏？"
			-- 中断当前效果处理，使后续破坏与降攻视为不同时处理
			Duel.BreakEffect()
			-- 破坏那只攻击力变为0的怪兽（注：YGO402警告——发动型效果e3未调用SetCategory(CATEGORY_DESTROY)且adtg未设置OperationInfo；因破坏属于攻击力因本效果变为0后的可选后续处理，属不必然破坏的常见省略写法，但外部效果若依赖CATEGORY_DESTROY分类判定则无法识别，规范上可考虑补设CATEGORY_ATKCHANGE与CATEGORY_DESTROY）
			Duel.Destroy(tc,REASON_EFFECT)
		end
	end
end
