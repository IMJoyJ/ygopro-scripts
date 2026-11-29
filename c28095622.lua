--ゴーストリックの妖狐
local s,id,o=GetID()
-- 卡片初始化函数，注册超量召唤手续（含里侧「鬼计」怪兽叠放）、①效果破坏抗性、②卡组特召效果及每回合从额外卡组特召本卡的全局次数限制
function s.initial_effect(c)
	aux.AddXyzProcedure(c,s.mfilter,2,2,s.smfilter,aux.Stringid(id,2))
	c:EnableReviveLimit()
	-- ①：只要这张卡在怪兽区域存在，不会被对方的效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e1:SetRange(LOCATION_MZONE)
	-- 设置效果破坏抗性的判定函数为仅免疫对方卡的效果破坏
	e1:SetValue(aux.indoval)
	c:RegisterEffect(e1)
	-- ②：1回合1次，把这张卡1个超量素材取除才能发动。从卡组把1只「鬼计」怪兽特殊召唤。这个效果的发动后，直到回合结束时自己不是暗属性怪兽不能特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	if not s.global_check then
		s.global_check=true
		-- 自己对「鬼计妖狐」1回合只能从额外卡组特殊召唤1次。
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_SPSUMMON_SUCCESS)
		ge1:SetOperation(s.checkop)
		-- 全局注册监听特殊召唤成功事件的连续效果，用于限制同名卡每回合从额外卡组仅能特殊召唤1次
		Duel.RegisterEffect(ge1,0)
	end
end
-- 过滤函数：检查刚特殊召唤成功的卡是否为玩家tp从额外卡组特殊召唤的本卡
function s.cfilter(c,tp)
	return c:IsOriginalCodeRule(id) and c:IsSummonPlayer(tp)
		and c:IsSummonLocation(LOCATION_EXTRA)
end
-- 事件处理函数：检查双方玩家是否从额外卡组特殊召唤了本卡，若是则为该玩家注册本回合禁止再从额外卡组特殊召唤本卡的限制
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	for p=0,1 do
		if eg:IsExists(s.cfilter,1,nil,p) then
			-- 自己对「鬼计妖狐」1回合只能从额外卡组特殊召唤1次。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
			e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
			e1:SetTargetRange(1,0)
			e1:SetTarget(s.splimit)
			e1:SetReset(RESET_PHASE+PHASE_END)
			-- 为对应玩家p注册直到回合结束时有效的额外卡组特殊召唤限制效果
			Duel.RegisterEffect(e1,p)
		end
	end
end
-- 特殊召唤限制过滤函数：禁止从额外卡组特殊召唤本卡
function s.splimit(e,c)
	return c:IsCode(id) and c:IsLocation(LOCATION_EXTRA)
end
-- 常规超量素材过滤函数：2星的「鬼计」怪兽
function s.mfilter(c)
	return c:IsSetCard(0x8d)
end
-- 叠放替代超量素材过滤函数：自己场上持有等级且里侧守备表示的「鬼计」怪兽
function s.smfilter(c)
	return c:IsSetCard(0x8d) and c:IsPosition(POS_FACEDOWN_DEFENSE) and c:IsLevelAbove(1)
end
-- ②效果的代价函数：检查并取除这张卡的1个超量素材
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 过滤可从卡组特殊召唤的「鬼计」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x8d) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的目标函数：检测自己怪兽区空位与卡组是否存在可特殊召唤的「鬼计」怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动检查：确认卡组存在可特殊召唤的「鬼计」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记从卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：从卡组特殊召唤1只「鬼计」怪兽，并施加直到回合结束时只能特殊召唤暗属性怪兽的限制
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次确认自己怪兽区有可用空位
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向发动玩家发送选择要特殊召唤的卡的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从卡组选择1只满足条件的「鬼计」怪兽
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将选中的「鬼计」怪兽表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	-- 这个效果的发动后，直到回合结束时自己不是暗属性怪兽不能特殊召唤。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetTarget(s.splimit2)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 为发动玩家注册直到回合结束时有效的暗属性特殊召唤限制效果
	Duel.RegisterEffect(e2,tp)
end
-- 特殊召唤限制过滤函数：禁止特殊召唤非暗属性的怪兽
function s.splimit2(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsAttribute(ATTRIBUTE_DARK)
end
