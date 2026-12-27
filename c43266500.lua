--太陽神の支配
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：场上有「拉之翼神龙」怪兽存在的场合才能发动。以下效果各适用。
-- ●从自己以及对方的墓地把怪兽各1只在自己场上特殊召唤。
-- ●场上有「拉之翼神龙」存在的场合，得到对方场上的全部怪兽的控制权。
-- ②：把墓地的这张卡除外，把自己场上1只「拉之翼神龙」怪兽解放才能发动。自己基本分回复那只怪兽的攻击力的数值。
local s,id,o=GetID()
-- 注册陷阱卡「太阳神的支配」的卡名引用列表（拉之翼神龙10000010），以及①场上有「拉之翼神龙」怪兽时发动的墓地双特召与夺取控制权效果e1、②墓地除外并解放「拉之翼神龙」怪兽回复基本分的效果e2。
function s.initial_effect(c)
	-- 记录本卡文本记载了卡号10000010（拉之翼神龙）。
	aux.AddCodeList(c,10000010)
	-- ①：场上有「拉之翼神龙」怪兽存在的场合才能发动。●从自己以及对方的墓地把怪兽各1只在自己场上特殊召唤。●场上有「拉之翼神龙」存在的场合，得到对方场上的全部怪兽的控制权。（这个卡名的①效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动效果"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_CONTROL+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，把自己场上1只「拉之翼神龙」怪兽解放才能发动。自己基本分回复那只怪兽的攻击力的数值。（这个卡名的②效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回复效果"
	e2:SetCategory(CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.reccost)
	e2:SetTarget(s.rectg)
	e2:SetOperation(s.recop)
	c:RegisterEffect(e2)
end
-- 定义条件筛选函数cfilter：检查卡片是否为表侧表示的「拉之翼神龙」字段（0x1f0）怪兽。
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1f0)
end
-- 效果①的发动条件函数condition：检查双方场上是否存在表侧表示的「拉之翼神龙」怪兽。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断双方怪兽区是否存在至少1只满足cfilter的怪兽。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
-- 定义特召筛选函数spfilter：检查怪兽能否以表侧表示被特殊召唤到自己场上。
function s.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
-- 定义条件筛选函数cfilter2：检查卡片是否为表侧表示的「拉之翼神龙」（卡号10000010）。
function s.cfilter2(c)
	return c:IsFaceup() and c:IsCode(10000010)
end
-- 效果①的目标与操作信息函数target：分别判断双墓地特召条件b1与夺取控制权条件b2，任一满足即可发动，并设置对应的操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取双方墓地中所有满足spfilter可被特殊召唤的怪兽组sg。
	local sg=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e,tp)
	-- 获取对方怪兽区中所有可变更控制权的怪兽组mg。
	local mg=Duel.GetMatchingGroup(s.cnfilter,tp,0,LOCATION_MZONE,nil)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	local b1=not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己怪兽区是否至少有2个可用空位（用于同时特召双方墓地各1只怪兽）。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>=2
		and sg:GetClassCount(Card.GetControler)>=2
	-- 判断b2条件：双方场上是否存在表侧表示的「拉之翼神龙」（10000010）。
	local b2=Duel.IsExistingMatchingCard(s.cfilter2,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		 and mg:GetCount()>0
	if chk==0 then
		return b1 or b2
	end
	if b1 then
		-- 若b1成立，设置特殊召唤操作信息，预计从双方墓地（PLAYER_ALL）特殊召唤2只怪兽。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,PLAYER_ALL,LOCATION_GRAVE)
	end
	if b2 then
		-- 若b2成立，设置控制权变更操作信息（CATEGORY_CONTROL），预计获得对方怪兽组mg的控制权。
		Duel.SetOperationInfo(0,CATEGORY_CONTROL,mg,mg:GetCount(),0,0)
	end
end
-- 定义子组校验函数cgheck（原脚本函数名拼写略作cgheck）：检查选出的2张怪兽控制者（此处指墓地所属玩家）种类数是否为2，即双方墓地各1只。
function s.cgheck(c)
	return c:GetClassCount(Card.GetControler)==2
end
-- 定义控制权筛选函数cnfilter：检查对方怪兽是否可以变更控制权（参数true忽略当前空位等临时检查）。
function s.cnfilter(c)
	return c:IsControlerCanBeChanged(true)
end
-- 效果①的处理函数activate：依次处理双方墓地各特召1只怪兽（检查「青眼精灵龙」限制、空位>=2及王家长眠之谷过滤）；若仍适用夺取控制权则执行控制权转移。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local res=false
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 判断自己怪兽区可用空位是否仍不少于2个。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>=2 then
		-- 重新获取双方墓地中满足spfilter且不受王家长眠之谷影响的怪兽组g。
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e,tp)
		if g:CheckSubGroup(s.cgheck,2,2) then
			-- 向tp发送选择提示消息HINTMSG_SPSUMMON（请选择要特殊召唤的卡）。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=g:SelectSubGroup(tp,s.cgheck,false,2,2)
			-- 检查选出的2只怪兽sg数量>1后将其表侧特殊召唤到自己场上，成功则标记res=true。【脚本提示/YGO308】SelectSubGroup返回值未做sg~=nil判空直接调用sg:GetCount()；虽然前文已有g:CheckSubGroup(s.cgheck,2,2)且cancelable=false正常不会返回nil，但防御性编程上仍建议改为if sg and sg:GetCount()>1以防nil报错。
			if sg:GetCount()>1 and Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)~=0 then
				res=true
			end
		end
	end
	-- 检查双方场上是否存在表侧表示的「拉之翼神龙」（10000010），决定是否适用夺取对方全部怪兽控制权的效果。
	if Duel.IsExistingMatchingCard(s.cfilter2,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) then
		if res then
			-- 若此前已成功特殊召唤怪兽（res为true），则插入Duel.BreakEffect()使其与后续夺取控制权视为不同时处理。
			Duel.BreakEffect()
		end
		-- 获取对方怪兽区中所有可变更控制权的怪兽组g。
		local g=Duel.GetMatchingGroup(s.cnfilter,tp,0,LOCATION_MZONE,nil)
		-- 使tp获得对方怪兽组g的控制权。
		Duel.GetControl(g,tp)
	end
end
-- 定义解放筛选函数recfilter：检查怪兽是否为「拉之翼神龙」字段（0x1f0）且攻击力大于0。
function s.recfilter(c)
	return c:IsSetCard(0x1f0) and c:GetAttack()>0
end
-- 效果②的代价函数reccost：先检查并除外墓地这张卡，再选择并解放自己场上1只攻击力大于0的「拉之翼神龙」怪兽，将其攻击力记录到Label中。
function s.reccost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100,0)
	local c=e:GetHandler()
	-- 发动前检查（chk==0）：确认墓地这张卡可作为代价除外（aux.bfgcost），且自己场上存在可解放的攻击力>0的「拉之翼神龙」怪兽。
	if chk==0 then return aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk) and Duel.CheckReleaseGroup(tp,s.recfilter,1,nil) end
	-- 执行aux.bfgcost将墓地这张卡以代价原因表侧除外。
	aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 向tp发送选择提示消息HINTMSG_RELEASE（请选择要解放的卡）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 让tp从自己场上选择1只满足recfilter的怪兽准备解放。
	local g=Duel.SelectReleaseGroup(tp,s.recfilter,1,1,nil)
	e:SetLabel(100,g:GetFirst():GetAttack())
	-- 以代价原因（REASON_COST）解放选中的怪兽g（其攻击力已在上一行存入e:SetLabel）。
	Duel.Release(g,REASON_COST)
end
-- 效果②的目标函数rectg：读取reccost存入Label的解放怪兽攻击力rec，校验标记位100后将其设为目标回复数值并设置回复操作信息。
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	local label,rec=e:GetLabel()
	if chk==0 then
		e:SetLabel(0,0)
		if label~=100 then return false end
		return true
	end
	e:SetLabel(0,0)
	-- 将当前连锁的目标玩家设为发动玩家tp。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的目标参数设为要回复的基本分数值rec。
	Duel.SetTargetParam(rec)
	-- 设置当前连锁的回复操作信息（CATEGORY_RECOVER），预计使tp回复rec点基本分。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,rec)
end
-- 效果②的处理函数recop：从连锁信息读取目标玩家与回复数值并执行基本分回复。
function s.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息读取目标玩家p与目标参数d（解放怪兽的攻击力）。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因使玩家p回复d点基本分。
	Duel.Recover(p,d,REASON_EFFECT)
end
