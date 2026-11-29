--Angelechy Seneschal
local s,id,o=GetID()
-- 定义同调召唤手续与苏生限制，并注册特召时双方额外特召天使族同调的必发效果以及被「具象天使」攻击时无效攻击并转移控制权的必发效果
function s.initial_effect(c)
	-- 添加同调召唤手续：调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤的场合发动。这张卡不能作为超量·连接召唤的素材，从场上离开的场合回到卡组，双方可以各自从自身的额外卡组把1只天使族同调怪兽效果无效且附上相同限制地特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡被「具象天使」怪兽选择作为攻击对象时发动。那次攻击无效，这张卡的控制权转移给对方。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_CONTROL)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_BE_BATTLE_TARGET)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.negcon)
	e2:SetTarget(s.negtg)
	e2:SetOperation(s.negop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选可特殊召唤且场上存在可用额外怪兽区空位的天使族同调怪兽
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_FAIRY) and c:IsType(TYPE_SYNCHRO) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查将额外卡组的该怪兽特殊召唤时场上是否存在可用的出怪兽空位
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 效果①的目标检查：必发效果，检查阶段直接返回true
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- 辅助函数：为指定怪兽注册不能作为连接/超量召唤素材以及离场时返回卡组的单卡限制效果
function s.regeff(c)
	-- 不能作为连接召唤的素材，
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	e1:SetRange(LOCATION_MZONE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
	c:RegisterEffect(e2)
	-- 从场上离开的场合回到卡组。①：这张卡特殊召唤的场合发动，对自身适用不能作为超量·连接素材与离场回卡组的限制，之后双方可以各自从自身额外卡组把1只天使族同调怪兽特殊召唤，
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetReset(RESET_EVENT+RESETS_REDIRECT)
	e3:SetValue(LOCATION_DECK)
	c:RegisterEffect(e3,true)
end
-- 效果①的处理：先对自身适用素材与离场限制，再按回合玩家顺序让双方各自选发从额外卡组无效特召1只天使族同调怪兽并适用相同限制
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		s.regeff(c)
	end
	local ss=false
	-- 按当前回合玩家优先、非回合玩家在后的顺序遍历双方玩家
	for p in aux.TurnPlayers() do
		-- 检查当前玩家额外卡组中是否存在可特殊召唤的天使族同调怪兽
		if Duel.IsExistingMatchingCard(s.spfilter,p,LOCATION_EXTRA,0,1,nil,e,p)
			-- 询问当前玩家是否从自身额外卡组特殊召唤1只天使族同调怪兽
			and Duel.SelectYesNo(p,aux.Stringid(id,3)) then
			-- 向当前玩家发送提示，选择要特殊召唤的卡
			Duel.Hint(HINT_SELECTMSG,p,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 让当前玩家从自身额外卡组选择1只符合条件的天使族同调怪兽
			local sc=Duel.SelectMatchingCard(p,s.spfilter,p,LOCATION_EXTRA,0,1,1,nil,e,p):GetFirst()
			-- 对所选怪兽执行分步特殊召唤，以表侧表示特殊召唤到该玩家场上
			if Duel.SpecialSummonStep(sc,0,p,p,false,false,POS_FACEUP) then
				ss=true
				-- （特殊召唤的怪兽的）效果无效化，
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_DISABLE)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				sc:RegisterEffect(e1)
				-- （并使该怪兽的效果处理无效化，）
				local e2=Effect.CreateEffect(c)
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetCode(EFFECT_DISABLE_EFFECT)
				e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e2:SetValue(RESET_TURN_SET)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				sc:RegisterEffect(e2)
				s.regeff(sc)
			end
		end
	end
	if ss then
		-- 统一完成前面通过分步召唤进行的全部特殊召唤处理
		Duel.SpecialSummonComplete()
	end
end
-- 效果②的发动条件检查：判断正在攻击这张卡的怪兽是否为表侧表示的「具象天使」怪兽
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	local bc=e:GetHandler():GetBattleTarget()
	return bc and bc:IsFaceup() and bc:IsSetCard(0x1e2)
end
-- 效果②的目标检查：必发效果，声明改变这张卡控制权的操作信息
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 声明将改变这张卡控制权的操作信息
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,e:GetHandler(),1,0,0)
end
-- 效果②的处理：无效此次攻击，并将这张卡的控制权转移给对方
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 无效本次攻击，并确认这张卡仍在场上且与当前连锁关联
	if Duel.NegateAttack() and c:IsRelateToChain() then
		-- 使对方获得这张卡的控制权
		Duel.GetControl(c,1-tp)
	end
end
