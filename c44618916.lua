--アマゾネスの格闘戦士－蹴殺の舞い－
local s,id,o=GetID()
-- 初始化卡片效果，登记卡名记述并注册①②③效果
function s.initial_effect(c)
	-- 登记此卡效果文本中记述了「鹰身女郎」(76812113)的卡名
	aux.AddCodeList(c,76812113)
	-- ①：这张卡用抽卡以外的方法加入手卡的场合才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_TO_HAND)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤成功的场合才能发动。从卡组把1张有「鹰身女郎」的卡名记述的魔法·陷阱卡在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,id+o)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- ③：自己的表侧表示「亚马逊」怪兽和对方怪兽进行战斗的伤害计算时才能发动。那2只怪兽不会被那次战斗破坏，那次战斗发生的对自己的战斗伤害变成0。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e4:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id+o*2)
	e4:SetCondition(s.indcon)
	e4:SetOperation(s.indop)
	c:RegisterEffect(e4)
end
-- ①效果发动条件：判断这张卡是否不是通过抽卡加入手卡
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsReason(REASON_DRAW)
end
-- ①效果目标检查：检查自己怪兽区是否有空位且这张卡可以特殊召唤
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区是否有可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：将自身特殊召唤1只
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果处理：若这张卡仍与当前连锁相关，则将其表侧表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自身仍与连锁相关后，在自己场上表侧表示特殊召唤
	if c:IsRelateToChain() then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
-- 过滤函数：筛选卡组中有「鹰身女郎」卡名记述且可盖放的魔法·陷阱卡
function s.filter(c)
	-- 判断卡片是否记述了「鹰身女郎」、属于魔法或陷阱卡且可以盖放
	return aux.IsCodeListed(c,76812113) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
-- ②效果目标检查：确认卡组中存在满足条件的可盖放魔法·陷阱卡
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否有至少1张符合s.filter条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
end
-- ②效果处理：提示玩家从卡组选择1张符合条件的魔法·陷阱卡并盖放到场上
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 发送提示信息，让玩家选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 从自己卡组选择1张符合条件的魔法·陷阱卡并获取该卡对象
	local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	-- 若成功选到卡，则将其盖放到自己场上
	if tc then Duel.SSet(tp,tc) end
end
-- ③效果发动条件：检查自己场上表侧表示的「亚马逊」怪兽是否正与对方怪兽进行战斗
function s.indcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己场上处于战斗中的己方怪兽a与对方怪兽d
	local a,d=Duel.GetBattleMonster(tp)
	return a and d and a:IsSetCard(0x4) and a:IsFaceup()
end
-- ③效果处理：赋予双方战斗怪兽本次伤害阶段战破抗性，并使自己本次战斗伤害为0
function s.indop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次战斗中攻击方的怪兽
	local a=Duel.GetAttacker()
	local d=a:GetBattleTarget()
	if d and a:IsRelateToBattle() and d:IsRelateToBattle() then
		local g=Group.FromCards(a,d)
		-- 遍历战斗双方的怪兽卡片组
		for tc in aux.Next(g) do
			-- 赋予进行战斗的双方怪兽直到伤害阶段结束不会被战斗破坏的效果。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
			e2:SetValue(1)
			e2:SetReset(RESET_PHASE+PHASE_DAMAGE)
			tc:RegisterEffect(e2)
		end
	end
	-- 注册玩家效果，使本次伤害阶段发生的对自己的战斗伤害变成0。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetTargetRange(1,0)
	e3:SetReset(RESET_PHASE+PHASE_DAMAGE)
	-- 为控制者tp注册免除本次战斗伤害的玩家效果
	Duel.RegisterEffect(e3,tp)
end
