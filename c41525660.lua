--ヴァリアンツの忍者－南月
-- 效果：
-- ←1 【灵摆】 1→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：场地区域有「群豪世界-真罗万象」存在的场合或者自己场上有水属性「群豪」怪兽存在的场合才能发动。这张卡在正对面的自己的主要怪兽区域特殊召唤。
-- 【怪兽效果】
-- 这个卡名的①②的怪兽效果1回合各能使用1次。
-- ①：以这张卡以外的主要怪兽区域1只怪兽为对象才能发动。那只怪兽的位置向那个相邻的怪兽区域移动。
-- ②：怪兽区域的这张卡向其他的怪兽区域移动的场合，以自己的魔法与陷阱区域1张「群豪」怪兽卡为对象才能发动。那张卡在那个正对面的自己的主要怪兽区域特殊召唤。
function c41525660.initial_effect(c)
	-- 记录卡面上记载的关联卡号49568943（「群豪世界-真罗万象」）
	aux.AddCodeList(c,49568943)
	-- 为这张卡添加灵摆怪兽属性及灵摆卡的发动效果
	aux.EnablePendulumAttribute(c)
	-- ←1 【灵摆】 1→ 这个卡名的灵摆效果1回合只能使用1次。①：场地区域有「群豪世界-真罗万象」存在的场合或者自己场上有水属性「群豪」怪兽存在的场合才能发动。这张卡在正对面的自己的主要怪兽区域特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,41525660)
	e1:SetCondition(c41525660.spcon)
	e1:SetTarget(c41525660.sptg)
	e1:SetOperation(c41525660.spop)
	c:RegisterEffect(e1)
	-- 【怪兽效果】 这个卡名的①②的怪兽效果1回合各能使用1次。①：以这张卡以外的主要怪兽区域1只怪兽为对象才能发动。那只怪兽的位置向那个相邻的怪兽区域移动。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,41525661)
	e2:SetTarget(c41525660.seqtg)
	e2:SetOperation(c41525660.seqop)
	c:RegisterEffect(e2)
	-- ②：怪兽区域的这张卡向其他的怪兽区域移动的场合，以自己的魔法与陷阱区域1张「群豪」怪兽卡为对象才能发动。那张卡在那个正对面的自己的主要怪兽区域特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_MOVE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,41525662)
	e3:SetCondition(c41525660.mvcon)
	e3:SetTarget(c41525660.mvtg)
	e3:SetOperation(c41525660.mvop)
	c:RegisterEffect(e3)
end
-- 条件过滤函数：筛选自己场上表侧表示的水属性「群豪」怪兽
function c41525660.cfilter(c)
	return c:IsSetCard(0x17d) and c:IsAttribute(ATTRIBUTE_WATER) and c:IsFaceup()
end
-- 灵摆①效果发动条件：检查场地区域是否存在「群豪世界-真罗万象」或自己场上是否存在水属性「群豪」怪兽
function c41525660.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定「群豪世界-真罗万象」环境是否生效，或自己怪兽区是否存在满足条件的水属性「群豪」怪兽
	return Duel.IsEnvironment(49568943) or Duel.IsExistingMatchingCard(c41525660.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 灵摆①效果目标检查函数：计算正对面主要怪兽区掩码并确认自身可特殊召唤至该位置
function c41525660.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local zone=1<<c:GetSequence()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone) end
	-- 登记效果操作信息：预计将自身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 灵摆①效果处理函数：在自身仍与效果关联时将其特殊召唤至正对面的自己主要怪兽区域
function c41525660.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local zone=1<<c:GetSequence()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示特殊召唤到自己主要怪兽区域中正对面的指定格子（zone）
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP,zone)
	end
end
-- 过滤函数：检查主要怪兽区（序号0~4）的怪兽是否至少有一个相邻的空怪兽格可供移动
function c41525660.filter(c)
	local seq=c:GetSequence()
	local tp=c:GetControler()
	if seq>4 then return false end
	-- 检查该怪兽左侧（seq-1）是否为可用的主要怪兽区空格
	return (seq>0 and Duel.CheckLocation(tp,LOCATION_MZONE,seq-1))
		-- 检查该怪兽右侧（seq+1）是否为可用的主要怪兽区空格
		or (seq<4 and Duel.CheckLocation(tp,LOCATION_MZONE,seq+1))
end
-- 怪兽①效果目标选择与检查函数：处理对象转移校验并从双方主要怪兽区选择这张卡以外的可移动怪兽
function c41525660.seqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】if chkc 分支缺少自身排除条件（chkc~=e:GetHandler()），与同函数 IsExistingTarget/SelectTarget 排除自身不一致；卡文明确要求「这张卡以外」，对方若连锁《暗迁士》等转移效果对象的卡，将可把对象非法转移到本卡自身并甚至诱发本卡移动效果
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c41525660.filter(chkc) end
	-- 检查双方主要怪兽区是否存在这张卡以外至少1只满足相邻移动条件的怪兽
	if chk==0 then return Duel.IsExistingTarget(c41525660.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
	-- 向玩家发送选择移动位置怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(41525660,0))  --"请选择移动位置的怪兽"
	-- 从双方主要怪兽区选择这张卡以外的1只可移动怪兽作为效果对象
	Duel.SelectTarget(tp,c41525660.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,e:GetHandler())
end
-- 怪兽①效果处理函数：计算目标怪兽左右相邻的空格供操作玩家选择，并将其移动到选定的格子
function c41525660.seqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个对象怪兽
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local seq=tc:GetSequence()
	if seq>4 then return end
	local flag=0
	local p=tc:GetControler()
	-- 若目标左侧格可用，则将对应位掩码加入可选区域 flag
	if seq>0 and Duel.CheckLocation(p,LOCATION_MZONE,seq-1) then flag=flag|(1<<(seq-1)) end
	-- 若目标右侧格可用，则将对应位掩码加入可选区域 flag
	if seq<4 and Duel.CheckLocation(p,LOCATION_MZONE,seq+1) then flag=flag|(1<<(seq+1)) end
	if flag==0 then return end
	if p~=tp then flag=flag<<16 end
	-- 向玩家发送选择要移动到的位置的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)  --"请选择要移动到的位置"
	-- 让操作玩家在指定控制者场地的主要怪兽区中选择一个相邻的可用空格
	local s=Duel.SelectField(tp,1,LOCATION_MZONE,LOCATION_MZONE,~flag)
	if p~=tp then s=s>>16 end
	local nseq=math.log(s,2)
	-- 将目标怪兽移动到玩家选定的主要怪兽区序号 nseq
	Duel.MoveSequence(tc,nseq)
end
-- 怪兽②效果发动条件：确认这张卡是从怪兽区域移动到其他怪兽区域（位置序号改变或控制者变更）
function c41525660.mvcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsLocation(LOCATION_MZONE)
		and (c:GetPreviousSequence()~=c:GetSequence() or c:GetPreviousControler()~=tp)
end
-- 过滤函数：筛选自己魔陷区（序号0~4）表侧表示、原类型为怪兽的「群豪」卡，且可特殊召唤到其正对面的自己主要怪兽区
function c41525660.spfilter(c,e,tp)
	local zone=1<<c:GetSequence()
	return c:IsSetCard(0x17d) and c:IsFaceup() and c:GetSequence()<=4 and c:GetOriginalType()&TYPE_MONSTER~=0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
end
-- 怪兽②效果目标选择与检查函数：校验魔陷区对象转移条件并选择1张可特召的「群豪」怪兽卡
function c41525660.mvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) and c41525660.spfilter(chkc,e,tp) end
	-- 检查自己魔法与陷阱区域是否存在满足条件的「群豪」怪兽卡
	if chk==0 then return Duel.IsExistingTarget(c41525660.spfilter,tp,LOCATION_SZONE,0,1,nil,e,tp) end
	-- 向玩家发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己魔法与陷阱区域选择1张满足条件的「群豪」怪兽卡作为对象
	local g=Duel.SelectTarget(tp,c41525660.spfilter,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
	-- 登记效果操作信息：预计特殊召唤所选的1张卡
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 怪兽②效果处理函数：在对象仍与效果关联时将其特殊召唤到其正对面的自己主要怪兽区
function c41525660.mvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个对象卡片
	local tc=Duel.GetFirstTarget()
	local zone=1<<tc:GetSequence()
	if tc:IsRelateToEffect(e) then
		-- 将目标「群豪」怪兽卡以表侧表示特殊召唤到其正对面指定的自己主要怪兽区（zone）
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP,zone)
	end
end
