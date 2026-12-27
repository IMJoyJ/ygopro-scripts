--S－Force ミスティファイ
-- 效果：
-- 包含「治安战警队」怪兽的怪兽2只以上
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：只要这张卡的正对面有对方怪兽存在，对方不能把这张卡作为效果的对象，不能用怪兽发动的效果把怪兽特殊召唤。
-- ②：自己·对方回合，以场上1只怪兽为对象才能发动。那只怪兽的位置向那个控制者的其他的主要怪兽区域移动。
local s,id,o=GetID()
-- 初始化卡片效果：设置苏生限制与包含「治安战警队」怪兽的2只以上连接召唤手续，并注册①防取对象与封锁对方怪兽发动效果特招的永续效果、②自由时点移动场上怪兽位置的诱发即时效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 包含「治安战警队」怪兽的怪兽2只以上（此处 minc=2, maxc=3，连接值匹配由卡片本身决定）
	aux.AddLinkProcedure(c,nil,2,3,s.lcheck)
	-- ①：只要这张卡的正对面有对方怪兽存在，对方不能把这张卡作为效果的对象
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(s.indcon)
	-- 设置取对象限制的值函数 aux.tgoval，仅允许己方玩家以这张卡为对象（即对方不能作为对象）
	e1:SetValue(aux.tgoval)
	c:RegisterEffect(e1)
	-- ①：只要这张卡的正对面有对方怪兽存在，对方不能用怪兽发动的效果把怪兽特殊召唤。（真实缺陷：关联的 sumlimit 回调缺少 se 判空保护，详见第51行）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(0,1)
	e2:SetCondition(s.indcon)
	e2:SetTarget(s.sumlimit)
	c:RegisterEffect(e2)
	-- ②：自己·对方回合，以场上1只怪兽为对象才能发动。那只怪兽的位置向那个控制者的其他的主要怪兽区域移动。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))  --"移动"
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCountLimit(1,id)
	e3:SetTarget(s.zonetg)
	e3:SetOperation(s.zoneop)
	c:RegisterEffect(e3)
end
-- 连接素材组检查：确认所选素材中包含至少1只卡名带有「治安战警队」（0x156）字段的怪兽
function s.lcheck(g,lc)
	return g:IsExists(Card.IsLinkSetCard,1,nil,0x156)
end
-- 纵列过滤条件：检查卡片是否为场上存在的对方怪兽
function s.cfilter(c,tp)
	return c:IsType(TYPE_MONSTER) and c:IsControler(1-tp) and c:IsOnField()
end
-- 效果①的适用条件：获取与这张卡同一纵列的其他卡，确认其中存在对方场上的怪兽（即正对面有对方怪兽）
function s.indcon(e)
	local cg=e:GetHandler():GetColumnGroup()
	return cg:IsExists(s.cfilter,1,nil,e:GetHandlerPlayer())
end
-- 特殊召唤限制回调：限制对方通过怪兽发动的效果特殊召唤怪兽（真实缺陷：未对 se 判空，详见第51行）
function s.sumlimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- 【真实缺陷 / YGO389】EFFECT_CANNOT_SPECIAL_SUMMON 的 SetTarget 回调直接调用 se:IsActiveType(TYPE_MONSTER) 和 se:IsActivated()，未对第7参数 se 进行判空保护。在规则特招或非连锁 IsPlayerCanSpecialSummon* 校验路径中 se 可能为 nil，导致运行时报错（attempt to index a nil value）。因本卡只禁止「怪兽发动的效果」特招、不禁止规则特招，应改为：return se and se:IsActiveType(TYPE_MONSTER) and se:IsActivated()
	return se:IsActiveType(TYPE_MONSTER) and se:IsActivated()
		and c:IsType(TYPE_MONSTER)
end
-- 目标怪兽过滤条件：检查该怪兽控制者的主要怪兽区域是否还有其他空余格子可供移动
function s.filter(c)
	-- 检查目标怪兽控制者的主要怪兽区域（LOCATION_MZONE）可用空格数是否大于 0
	return Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE,PLAYER_NONE,0)>0
end
-- 效果②的目标函数：检查并选择场上1只其控制者主要怪兽区有空位的怪兽作为对象
function s.zonetg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
	-- 发动条件检查：确认双方场上存在至少1只控制者主要怪兽区仍有空位的怪兽
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向己方玩家发送选择要移动位置的怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,1))  --"请选择移动位置的怪兽"
	-- 选择场上1只符合条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 效果②的处理函数：确认目标怪兽仍与连锁相关且控制者主要怪兽区有空位后，由效果发动者选择目标控制者场上1个空余主要怪兽区并将其移动过去
function s.zoneop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选定的目标怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认目标怪兽仍与本连锁保持联系，且其控制者的主要怪兽区域仍有可用空位，否则终止处理
	if not tc:IsRelateToChain() or Duel.GetLocationCount(tc:GetControler(),LOCATION_MZONE,PLAYER_NONE,0)<=0 then return end
	-- 向己方玩家发送选择要移动到的位置的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)  --"请选择要移动到的位置"
	if tc:IsControler(tp) then
		-- 当目标怪兽属于己方时，让己方玩家选择己方主要怪兽区的1个可用空位并返回区域位掩码
		local fd=Duel.SelectDisableField(tp,1,LOCATION_MZONE,0,0)
		-- 向己方玩家高亮提示选中的目标格子区域
		Duel.Hint(HINT_ZONE,tp,fd)
		local seq=math.log(fd,2)
		-- 将己方怪兽 tc 移动到计算出的目标格子序号 seq
		Duel.MoveSequence(tc,seq)
	else
		-- 当目标怪兽属于对方时，让己方玩家选择对方主要怪兽区的1个可用空位并返回区域位掩码
		local fd=Duel.SelectDisableField(tp,1,0,LOCATION_MZONE,0)
		-- 向己方玩家高亮提示选中的对方目标格子区域
		Duel.Hint(HINT_ZONE,tp,fd)
		local nseq=math.log(bit.rshift(fd,16),2)
		-- 将对方怪兽 tc 移动到计算出的目标格子序号 nseq
		Duel.MoveSequence(tc,nseq)
	end
end
