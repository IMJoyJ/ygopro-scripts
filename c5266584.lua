--転生炎獣バステラ
local s,id,o=GetID()
-- 初始化卡牌效果：注册从手卡特召并调整场上怪兽等级的起动效果(e1)、此卡已在墓地的状态检测效果(e0)以及除外墓地自身从卡组盖放「转生炎兽」陷阱卡的诱发效果(e2)
function s.initial_effect(c)
	-- ①：自己场上的怪兽不存在的场合或者只有「转生炎兽」怪兽的场合才能发动。这张卡从手卡特殊召唤。那之后，可以选场上1只表侧表示怪兽，那只怪兽的等级上升或下降1星。（这个卡名的①效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 注册“此卡已在墓地”状态追踪效果e0，防止在连接召唤的同一连锁中提前入墓导致的误触发
	local e0=aux.AddThisCardInGraveAlreadyCheck(c)
	-- ②：这张卡在墓地存在的状态，自己把连接3以上的炎属性怪兽连接召唤的场合，把墓地的这张卡除外才能发动。从卡组把1张「转生炎兽」陷阱卡在自己场上盖放。（这个卡名的②效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetLabelObject(e0)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.setcon)
	-- 设置效果②的发动代价为将墓地的这张卡除外(aux.bfgcost)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
-- 过滤己方怪兽区中里侧表示或非「转生炎兽」字段的怪兽
function s.cfilter(c)
	return c:IsFacedown() or not c:IsSetCard(0x119)
end
-- 效果①的发动条件：检查己方怪兽区是否不存在里侧怪兽或非「转生炎兽」怪兽
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断己方怪兽区中不存在满足s.cfilter的非合法怪兽（即空场或全为表侧「转生炎兽」怪兽）
	return not Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 效果①的目标设定：检查己方怪兽区空位与自身特召条件，并设置特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动检查阶段确认己方怪兽区至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向引擎声明当前连锁将执行特殊召唤自身的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 过滤场上表侧表示且拥有等级（1星以上）的怪兽
function s.lvfilter(c)
	return c:IsFaceup() and c:IsLevelAbove(1)
end
-- 效果①的处理函数：先从手卡特殊召唤自身，之后可选择场上1只表侧表示怪兽使其等级上升1或下降1
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自身仍与连锁关联并将其表侧表示特殊召唤成功
	if c:IsRelateToChain() and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0
		-- 并且检查双方场上是否存在至少1只表侧表示且有等级的怪兽
		and Duel.IsExistingMatchingCard(s.lvfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		-- 并且询问控制者是否发动追加调整怪兽等级的效果
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		-- 插入效果中断，使之后的等级变更与特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 发送选择提示，要求玩家选择要调整等级的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
		-- 让玩家从双方场上选择1只表侧表示且有等级的怪兽
		local tg=Duel.SelectMatchingCard(tp,s.lvfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
		-- 在场上播放选中怪兽的高亮提示动画
		Duel.HintSelection(tg)
		local tc=tg:GetFirst()
		-- 弹出选项让玩家选择将选中怪兽的等级上升1星还是下降1星（2星以上才可选下降）
		local op=aux.SelectFromOptions(tp,
			{true,aux.Stringid(id,3),1},
			{tc:IsLevelAbove(2),aux.Stringid(id,4),-1})
		-- 选中的怪兽的等级上升1星或下降1星
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(op)
		tc:RegisterEffect(e1)
	end
end
-- 连接召唤触发过滤函数：检查被特召的卡是否为己方表侧连接召唤的连接3以上炎属性怪兽且非因e0关联效果送墓同期召唤
function s.cfilter2(c,tp,se)
	return c:IsSummonPlayer(tp) and c:IsAttribute(ATTRIBUTE_FIRE)
		and c:IsLinkAbove(3) and c:IsSummonType(SUMMON_TYPE_LINK) and c:IsFaceup()
		and (se==nil or c:GetReasonEffect()~=se)
end
-- 效果②的发动条件：读取e0记录的关联效果并检查召唤事件中是否存在满足条件的炎属性连接怪兽
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local se=e:GetLabelObject():GetLabelObject()
	return eg:IsExists(s.cfilter2,1,nil,tp,se)
end
-- 过滤卡组中可盖放的「转生炎兽」陷阱卡
function s.setfilter(c)
	return c:IsSetCard(0x119) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
-- 效果②的发动检测：确认己方卡组中存在至少1张可盖放的「转生炎兽」陷阱卡
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动检查阶段确认己方卡组存在满足s.setfilter条件的陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
-- 效果②的处理函数：从卡组选择1张「转生炎兽」陷阱卡盖放到己方场上
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 发送选择提示，要求玩家选择要从卡组盖放的陷阱卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 从己方卡组选择1张「转生炎兽」陷阱卡
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的陷阱卡盖放到己方场上
		Duel.SSet(tp,g:GetFirst())
	end
end
