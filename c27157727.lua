--隠し砦 ストロング・ホールド
-- 效果：
-- ①：这张卡发动后变成持有以下效果的效果怪兽（机械族·地·4星·攻0/守2000）在怪兽区域特殊召唤（也当作陷阱卡使用）。
-- ●这张卡的攻击力上升自己场上的「光之黄金柜」以及有那个卡名记述的怪兽数量×1000。
-- ●1回合1次，自己场上有「光之黄金柜」存在的场合，对方怪兽的攻击宣言时才能发动。那只怪兽破坏。
local s,id,o=GetID()
-- 初始化卡片效果：记述「光之黄金柜」(79791878)卡名，并注册①陷阱怪兽发动特召、②按场上「光之黄金柜」及相关怪兽数量上升攻击力、③对方怪兽攻击宣言时破坏该怪兽的三个效果
function s.initial_effect(c)
	-- 为这张卡注册卡名记述列表：记录本卡文本中记述了「光之黄金柜」(79791878)
	aux.AddCodeList(c,79791878)
	-- ①：这张卡发动后变成持有以下效果的效果怪兽（机械族·地·4星·攻0/守2000）在怪兽区域特殊召唤（也当作陷阱卡使用）。（注：s.target缺少e:IsCostChecked()校验，存在YGO341缺陷）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ●这张卡的攻击力上升自己场上的「光之黄金柜」以及有那个卡名记述的怪兽数量×1000。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.atkcon)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	-- ●1回合1次，自己场上有「光之黄金柜」存在的场合，对方怪兽的攻击宣言时才能发动。那只怪兽破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.descon)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- 【脚本缺陷/YGO341】陷阱怪兽发动效果①的target回调s.target：仅检查了怪兽区有空位且玩家能特殊召唤该参数的效果陷阱怪兽，缺少e:IsCostChecked()校验（也未检查e:IsHasType(EFFECT_TYPE_ACTIVATE)）。当事务回滚等复制发动陷阱的效果在墓地/其他位置以e:IsCostChecked()==false调用chk==0时，会导致无法作为陷阱怪兽特召的复制效果错误通过发动检查。应在chk==0分支中补充e:IsCostChecked()校验
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前校验自己怪兽区域是否有至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 同时校验玩家当前能否将1只机械族·地属性·4星·攻0/守2000的效果陷阱怪兽特殊召唤到场上
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id,0,TYPES_EFFECT_TRAP_MONSTER,0,2000,4,RACE_MACHINE,ATTRIBUTE_EARTH) end
	-- 声明当前连锁将把这张卡自身特殊召唤（1张）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果①的operation回调：处理时确认仍满足特殊召唤条件后，为这张卡附加效果怪兽与陷阱卡属性并以表侧表示在怪兽区域特殊召唤
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次校验玩家是否仍能特殊召唤该参数的效果陷阱怪兽，不能则中止处理
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,id,0,TYPES_EFFECT_TRAP_MONSTER,0,2000,4,RACE_MACHINE,ATTRIBUTE_EARTH) then return end
	c:AddMonsterAttribute(TYPE_EFFECT+TYPE_TRAP)
	-- 将这张卡作为自身效果特殊召唤（SUMMON_VALUE_SELF）到自己怪兽区域并表侧表示
	Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,true,false,POS_FACEUP)
end
-- 定义过滤函数atkfilter：筛选自己场上表侧表示的「光之黄金柜」或怪兽区域内有「光之黄金柜」卡名记述的表侧怪兽
function s.atkfilter(c)
	-- 判断卡c是否为表侧表示的「光之黄金柜」(79791878)，或是位于怪兽区域（LOCATION_MZONE）且记述了「光之黄金柜」卡名的表侧卡
	return (c:IsCode(79791878) or (aux.IsCodeListed(c,79791878) and c:IsLocation(LOCATION_MZONE))) and c:IsFaceup()
end
-- 效果②的适用条件函数atkcon：确认这张卡是通过自身陷阱怪兽效果特殊召唤到怪兽区域的
function s.atkcon(e)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF
end
-- 效果②的数值计算函数atkval：统计自己场上满足atkfilter的卡的数量并乘以1000作为攻击力上升值
function s.atkval(e,c)
	local tp=e:GetHandlerPlayer()
	-- 计算自己场上表侧表示的「光之黄金柜」以及有那个卡名记述的怪兽总数，乘以1000返回
	return Duel.GetMatchingGroupCount(s.atkfilter,tp,LOCATION_ONFIELD,0,nil)*1000
end
-- 定义过滤函数filter：筛选表侧表示的「光之黄金柜」(79791878)
function s.filter(c)
	return c:IsCode(79791878) and c:IsFaceup()
end
-- 效果③的发动条件函数descon：确认攻击怪兽由对方控制、自己场上有表侧表示的「光之黄金柜」，且本卡是通过自身效果特殊召唤的
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 校验当前攻击怪兽是否为对方控制，且自己场上存在表侧表示的「光之黄金柜」
	return Duel.GetAttacker():IsControler(1-tp) and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_ONFIELD,0,1,nil)
		and e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF
end
-- 效果③的target回调：获取当前攻击宣言的对方怪兽，确认其在场上后建立关联并声明破坏操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取当前进行攻击宣言的怪兽
	local tg=Duel.GetAttacker()
	if chk==0 then return tg:IsOnField() end
	-- 将攻击怪兽tg与当前连锁建立联系（不取对象）
	Duel.SetTargetCard(tg)
	-- 声明当前连锁将破坏攻击怪兽tg（1张）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tg,1,0,0)
end
-- 效果③的operation回调：获取关联的攻击怪兽，若仍与本效果关联则以效果破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时关联的攻击怪兽
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 以效果原因破坏该攻击怪兽
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
