--ミレニアムーン・メイデン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在手卡存在的场合才能发动。这张卡当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置。
-- ②：这张卡是当作永续魔法卡使用的状态，对方的效果发动的场合才能发动。这张卡特殊召唤，这个回合中，对方不能把自己场上的5星以上的幻想魔族·魔法师族怪兽作为效果的对象。
-- ③：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
local s,id,o=GetID()
-- 注册千年月少女的①②③三个效果
function s.initial_effect(c)
	-- ①：这张卡在手卡存在的场合才能发动。这张卡当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置。（这个卡名的①的效果1回合只能使用1次。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"当作魔法卡放置"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- ②：这张卡是当作永续魔法卡使用的状态，对方的效果发动的场合才能发动。这张卡特殊召唤，这个回合中，对方不能把自己场上的5星以上的幻想魔族·魔法师族怪兽作为效果的对象。（这个卡名的②的效果1回合只能使用1次。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- ③：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetTarget(s.indtg)
	e3:SetValue(1)
	c:RegisterEffect(e3)
end
-- 效果①的发动检查：确认自己魔法与陷阱区域有可用空位
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔法与陷阱区域是否至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
end
-- 效果①的处理函数：将自身以表侧表示放置到自己魔法与陷阱区域，并赋予改变类型为永续魔法的永续效果
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡从手卡以表侧表示移动到自己的魔法与陷阱区域并立即适用其效果
	if Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
		-- 这张卡当作永续魔法卡使用（直至离场前保持永续魔法卡类型，即使里侧表示也不重置该效果且不可被无效）
		local e1=Effect.CreateEffect(c)
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		c:RegisterEffect(e1)
	end
end
-- 效果②的发动条件：自身当前当作永续魔法卡使用且发动连锁的玩家为对方（注：rp~=tp 在 EVENT_CHAINING 下属误报/防御性建议，详见第55行注释）
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【误报 / 防御性建议 / YGO104】静态分析提示将 rp~=tp 改为 rp==1-tp 以防 PLAYER_NONE。但经核查 ocgcore processor.cpp:4286，EVENT_CHAINING 事件传入的 rp 始终为 clit.triggering_player（严格为 0 或 1，不可能是 PLAYER_NONE=2），因此在此事件上下文下 rp~=tp 与 rp==1-tp 语义完全等价、无实际缺陷；仅从代码规范角度可统一写作 rp==1-tp。
	return e:GetHandler():GetType()==TYPE_SPELL+TYPE_CONTINUOUS and rp~=tp
end
-- 效果②的发动检查：确认自己主要怪兽区有空位且可按千年月少女的怪兽参数进行特殊召唤，并登记特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区有空位且玩家可以将这张卡作为4星·光属性·幻想魔族·攻1500/守1300的效果怪兽特殊召唤
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x1ae,TYPE_MONSTER+TYPE_EFFECT,1500,1300,4,RACE_ILLUSION,ATTRIBUTE_LIGHT) end
	-- 登记当前连锁的特殊召唤操作信息（目标为这张卡自身）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果②的处理函数：将自身特殊召唤，成功时对发动玩家注册持续至回合结束的抗取对象效果与客户端提示效果
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身仍与本效果有联系并将其以表侧表示特殊召唤到自己场上（成功则继续适用保护效果）
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 这个回合中，对方不能把自己场上的5星以上的幻想魔族·魔法师族怪兽作为效果的对象。（全局持续适用，处理后新出场的符合条件怪兽同样受保护，符合官方裁定）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
		e1:SetTargetRange(LOCATION_MZONE,0)
		e1:SetTarget(s.efftg)
		-- 使用 aux.tgoval 限定仅阻止对方玩家的卡的效果取对象，己方效果仍可正常取对象
		e1:SetValue(aux.tgoval)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 向发动玩家注册持续至回合结束的抗取对象全局效果
		Duel.RegisterEffect(e1,tp)
		-- 注册仅用于客户端显示的「千年月少女」效果适用中提示效果，并包含 efftg 与 indtg 过滤函数定义
		local e2=Effect.CreateEffect(c)
		e2:SetDescription(aux.Stringid(id,2))  --"「千年月少女」效果适用中"
		e2:SetType(EFFECT_TYPE_FIELD)
		e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
		e2:SetReset(RESET_PHASE+PHASE_END)
		e2:SetTargetRange(1,0)
		-- 向发动玩家注册持续至回合结束的客户端提示效果
		Duel.RegisterEffect(e2,tp)
	end
end
-- 抗取对象效果的过滤函数：等级5以上且种族为幻想魔族或魔法师族的怪兽
function s.efftg(e,c)
	return c:IsLevelAbove(5) and c:IsRace(RACE_ILLUSION+RACE_SPELLCASTER)
end
-- 战破免疫效果的过滤函数：这张卡自身或正在与这张卡进行战斗的怪兽
function s.indtg(e,c)
	local tc=e:GetHandler()
	return c==tc or c==tc:GetBattleTarget()
end
