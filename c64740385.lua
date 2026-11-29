--太陽神の鉄檻－ラヴァ・ゴーレム
local s,id,o=GetID()
-- 初始化卡片效果：设置融合召唤手续，注册特殊召唤限制、不能作为融合素材、向对方场上规则特招的手续、每回合1次的特招计数标记，以及准备阶段的1000点伤害效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置融合召唤手续：需要自己场上的0x1ef字段怪兽1只＋场上表侧表示怪兽2只作为融合素材。
	aux.AddFusionProcFunFun(c,s.mfilter,s.mfilter2,2,true)
	-- 这张卡不用融合召唤以及以下方法不能特殊召唤，自己对这张卡1回合只能特殊召唤1次。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(s.ssplimit)
	c:RegisterEffect(e0)
	-- 这张卡不能作为融合素材。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- 可以把自己场上的0x1ef字段怪兽1只和场上表侧表示怪兽2只送去墓地，从额外卡组把这张卡在对方场上表侧表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SPSUM_PARAM)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetRange(LOCATION_EXTRA)
	e2:SetTargetRange(POS_FACEUP,1)
	e2:SetCondition(s.sprcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.sprop)
	e2:SetValue(s.spval)
	c:RegisterEffect(e2)
	-- 记录玩家本回合已通过融合召唤或自身手续特殊召唤过这张卡的次数限制（1回合只能1次）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCondition(s.condition)
	e3:SetOperation(s.regop)
	c:RegisterEffect(e3)
	-- 自己准备阶段发动。自己受到1000伤害。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_DAMAGE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(s.damcon)
	e4:SetTarget(s.damtg)
	e4:SetOperation(s.damop)
	c:RegisterEffect(e4)
end
-- 特殊召唤条件限制函数：仅允许以融合召唤方式进行，且召唤玩家本回合尚未特招过该卡名。
function s.ssplimit(e,se,sp,st)
	-- 检查召唤方式是否包含融合召唤且召唤玩家尚未获得本卡的回合特招标记。
	return bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION and Duel.GetFlagEffect(sp,id)==0
end
-- 第一融合素材过滤：须为融合怪兽控制者场上属于0x1ef字段的怪兽。
function s.mfilter(c,fc,sub,mg,sg)
	return c:IsControler(fc:GetControler()) and c:IsFusionSetCard(0x1ef) and c:IsOnField()
end
-- 第二融合素材过滤：须为场上表侧表示的怪兽。
function s.mfilter2(c,fc,sub,mg,sg)
	return c:IsFaceup() and c:IsOnField()
end
-- 组合素材检查辅助函数：确认选定卡是0x1ef字段怪兽且素材组中另存在至少2只表侧怪兽。
function s.cmfilter(c,fc,sub,mg,sg)
	return s.mfilter(c,fc) and mg:IsExists(Card.IsFaceup,2,c)
end
-- 规则特招素材过滤：须能当作特殊召唤用融合素材且可作为代价送去墓地。
function s.sprfilter(c,sc)
	return c:IsCanBeFusionMaterial(sc,SUMMON_TYPE_SPECIAL) and c:IsAbleToGraveAsCost()
end
-- 规则特招素材组校验：需包含所需素材组合，且送墓后对方主怪兽区仍有空位可从额外卡组特招此卡。
function s.fselect(g,tp,sc)
	-- 校验素材组满足0x1ef字段+2只表侧怪兽组合，且对方前排(0x1f)有额外卡组特招空位。
	return g:IsExists(s.cmfilter,1,nil,sc,nil,g) and Duel.GetLocationCountFromEx(1-tp,tp,g,sc,0x1f)>0
end
-- 规则特招发动条件：确认当前场上有3张可组成合法素材的怪兽，且自己本回合未特招过此卡名。
function s.sprcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取双方怪兽区中所有符合规则特招送墓条件的怪兽。
	local g=Duel.GetMatchingGroup(s.sprfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,c)
	-- 校验是否存在合法的3只素材组合且玩家本回合未触发过此卡特招限制。
	return g:CheckSubGroup(s.fselect,3,3,tp,c) and Duel.GetFlagEffect(tp,id)==0
end
-- 规则特招对象选择：提示玩家从双方怪兽区选择3只素材怪兽并暂存至效果标签对象中。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取双方怪兽区所有可作为规则特招素材的怪兽。
	local g=Duel.GetMatchingGroup(s.sprfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,c)
	-- 提示玩家选择要作为代价送去墓地的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local sg=g:SelectSubGroup(tp,s.fselect,true,3,3,tp,c)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
-- 规则特招处理：标记自身已正规规则特招，将素材送墓，并注册本回合剩余仅能再特招1次的全局限制。
function s.sprop(e,tp,eg,ep,ev,re,r,rp,c)
	e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD+RESET_PHASE+PHASE_END,0,1)
	local g=e:GetLabelObject()
	c:SetMaterial(g)
	-- 将选中的3只融合素材怪兽以特殊召唤原因送去墓地。
	Duel.SendtoGrave(g,REASON_SPSUMMON)
	g:DeleteGroup()
	-- 这个方法特殊召唤的回合，自己最多只能再进行1次特殊召唤（注册禁止超限特殊召唤的全局限制）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetLabel(s.getsummoncount(tp))
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家tp注册禁止超次数特殊召唤的全局玩家效果。
	Duel.RegisterEffect(e1,tp)
	-- 为玩家设置本回合剩余特殊召唤次数上限（最多再特招1次），并附带计算与伤害效果等后续辅助函数。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_LEFT_SPSUMMON_COUNT)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e2:SetTargetRange(1,0)
	e2:SetLabel(s.getsummoncount(tp))
	e2:SetValue(s.countval)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家tp注册限制剩余特殊召唤次数的全局效果。
	Duel.RegisterEffect(e2,tp)
end
-- 辅助计数函数：获取玩家tp在本回合内已执行的特殊召唤总次数。
function s.getsummoncount(tp)
	-- 查询玩家tp当回合已进行特殊召唤的累计次数。
	return Duel.GetActivityCount(tp,ACTIVITY_SPSUMMON)
end
-- 特殊召唤限制判定：若玩家当前特招次数已大于记录值加1（即已额外特招过1次），则禁止继续特招。
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return s.getsummoncount(sump)>(e:GetLabel()+1)
end
-- 剩余特招次数计算：若当前特招次数超过记录值加1则返回0次，否则返回1次。
function s.countval(e,re,tp)
	if s.getsummoncount(tp)>(e:GetLabel()+1) then return 0 else return 1 end
end
-- 指定该规则特招方式只能把怪兽放在主怪兽区(0x1f)。
function s.spval(e,c)
	return 0,0x1f
end
-- 特招成功标记条件：确认自身是通过融合召唤或自身规则特招出场的。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_FUSION) or c:GetFlagEffect(id)>0
end
-- 特招成功处理：为召唤玩家注册本回合已特招过此卡名的全局标记。
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	-- 在玩家场上注册持续至回合结束的本卡名特招限制标记。
	Duel.RegisterFlagEffect(e:GetHandler():GetSummonPlayer(),id,RESET_PHASE+PHASE_END,0,1)
end
-- 准备阶段烧血发动条件：确认当前是控制者自己的回合。
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为这张卡的控制者。
	return Duel.GetTurnPlayer()==tp
end
-- 准备阶段烧血目标设置：锁定控制者玩家与1000伤害数值并声明伤害操作信息。
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的目标玩家设为这张卡的控制者tp。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的目标参数设为伤害数值1000。
	Duel.SetTargetParam(1000)
	-- 声明本次效果处理将对控制者造成1000点效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,0,0,tp,1000)
end
-- 准备阶段烧血效果处理：读取目标玩家与伤害值并给予控制者1000点效果伤害。
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中提取目标玩家p与目标伤害值d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果伤害形式给予玩家p数值为d（1000）的伤害。
	Duel.Damage(p,d,REASON_EFFECT)
end
