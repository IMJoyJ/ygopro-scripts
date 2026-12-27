--黒魔導の執行官
-- 效果：
-- 这张卡不能通常召唤。把自己场上存在的1只「黑魔术师」解放的场合才能特殊召唤。只要这张卡在场上表侧表示存在，每次自己或者对方把通常魔法卡发动，给与对方基本分1000分伤害。
function c29436665.initial_effect(c)
	-- 注册卡片记载的卡名代码列表：本卡文本记载了「黑魔术师」(46986414)。
	aux.AddCodeList(c,46986414)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- 把自己场上存在的1只「黑魔术师」解放的场合才能特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetRange(LOCATION_HAND)
	e2:SetCondition(c29436665.spcon)
	e2:SetTarget(c29436665.sptg)
	e2:SetOperation(c29436665.spop)
	c:RegisterEffect(e2)
	-- 只要这张卡在场上表侧表示存在，每当有连锁效果发动时记录状态（配合 e4 判定通常魔法卡发动时本卡是否已在场）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	-- 使用公共辅助函数 aux.chainreg 在连锁发动时给本卡添加 FLAG_ID_CHAINING 标记，以便 e4 在连锁处理结束时确认发动时本卡是否在场。
	e3:SetOperation(aux.chainreg)
	c:RegisterEffect(e3)
	-- 只要这张卡在场上表侧表示存在，每次自己或者对方把通常魔法卡发动，给与对方基本分1000分伤害。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(29436665,0))
	-- 静态诊断确认冗余（Info / YGO402）：e4 为不入连锁的 EFFECT_TYPE_CONTINUOUS 效果，SetCategory(CATEGORY_DAMAGE) 仅用于入连锁效果，此处设置属于冗余代码（不影响实际结算，建议移除）。
	e4:SetCategory(CATEGORY_DAMAGE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_CHAIN_SOLVED)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(c29436665.dmgcon)
	e4:SetOperation(c29436665.dmgop)
	c:RegisterEffect(e4)
end
-- 特殊召唤解放素材过滤函数：检查该卡是否为「黑魔术师」(46986414)，且解放后腾出的怪兽区可用并满足自己控制或表侧表示的条件。
function c29436665.rfilter(c,tp)
	return c:IsCode(46986414)
		-- 确认解放该卡后自己怪兽区仍有至少 1 个可用空位，且该卡是自己控制的卡（含里侧）或对方场上的表侧表示卡（如受可解放对方怪兽效果影响时）。
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 特殊召唤手续条件检查函数：确认场上存在至少 1 只符合 rfilter 条件的可解放怪兽以特殊召唤本卡。
function c29436665.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查玩家 tp 的场上是否存在至少 1 只符合 rfilter 条件、可因特殊召唤原因解放的「黑魔术师」。
	return Duel.CheckReleaseGroupEx(tp,c29436665.rfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 特殊召唤手续目标选择函数：从可解放卡组中筛选符合 rfilter 的卡，供玩家选择 1 只并暂存到 LabelObject 中。
function c29436665.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取玩家 tp 场上可因特殊召唤原因解放的卡片组（不含手卡），并按 rfilter 筛选出符合条件的「黑魔术师」。
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c29436665.rfilter,nil,tp)
	-- 向玩家 tp 发送选择提示：请选择要解放的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤手续执行函数：取出先前选择的怪兽并将其解放。
function c29436665.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤原因(REASON_SPSUMMON)将选中的「黑魔术师」解放。
	Duel.Release(g,REASON_SPSUMMON)
end
-- 伤害效果触发条件：刚刚处理结束的连锁必须是通常魔法卡的发动(re:GetActiveType()==TYPE_SPELL 且含 EFFECT_TYPE_ACTIVATE)，且连锁发动时本卡已在场（带有 FLAG_ID_CHAINING 标记）。
function c29436665.dmgcon(e,tp,eg,ep,ev,re,r,rp)
	return re:GetActiveType()==TYPE_SPELL and re:IsHasType(EFFECT_TYPE_ACTIVATE) and e:GetHandler():GetFlagEffect(FLAG_ID_CHAINING)>0
end
-- 伤害效果处理函数：给与对方 1000 分效果伤害。
function c29436665.dmgop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因(REASON_EFFECT)给与对方玩家(1-tp) 1000 点伤害。
	Duel.Damage(1-tp,1000,REASON_EFFECT)
end
