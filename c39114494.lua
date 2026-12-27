--粛声なる祝福
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以「肃声之祝福」以外的自己的墓地·除外状态的1张「肃声」卡为对象才能发动。那张卡加入手卡。
-- ②：仪式怪兽以外的怪兽表侧表示召唤·特殊召唤的场合才能发动。等级合计直到变成仪式召唤的怪兽的等级以上为止，把自己的手卡·场上的怪兽解放，从手卡把1只战士族·龙族而光属性的仪式怪兽仪式召唤。这个效果特殊召唤的怪兽不会被战斗破坏。
function c39114494.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：以「肃声之祝福」以外的自己的墓地·除外状态的1张「肃声」卡为对象才能发动。那张卡加入手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(39114494,1))  --"回收「肃声」卡"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,39114494)
	e2:SetTarget(c39114494.thtg)
	e2:SetOperation(c39114494.thop)
	c:RegisterEffect(e2)
	-- ②：仪式怪兽以外的怪兽表侧表示召唤·特殊召唤的场合才能发动。等级合计直到变成仪式召唤的怪兽的等级以上为止，把自己的手卡·场上的怪兽解放，从手卡把1只战士族·龙族而光属性的仪式怪兽仪式召唤。这个效果特殊召唤的怪兽不会被战斗破坏（注：e3:SetCategory 误多加了 CATEGORY_TOKEN，实际并未特殊召唤衍生物）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(39114494,2))  --"仪式召唤战士族·龙族光属性仪式怪兽"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,39114495)
	e3:SetCondition(c39114494.ricon)
	e3:SetTarget(c39114494.ritg)
	e3:SetOperation(c39114494.riop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
end
-- ①效果对象筛选函数：不是「肃声之祝福」自身、表侧或墓地可见状态（IsFaceupEx）、属于「肃声」字段（0x1a6）且可以加入手卡的卡
function c39114494.filter(c,e,tp)
	return not c:IsCode(39114494) and c:IsFaceupEx() and c:IsSetCard(0x1a6) and c:IsAbleToHand()
end
-- e2的Target回调：检查并选择己方墓地或除外区的1张符合条件的「肃声」卡为对象，若对象在墓地则动态补上 CATEGORY_GRAVE_ACTION 和 CATEGORY_LEAVE_GRAVE
function c39114494.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and c39114494.filter(chkc,e,tp) end
	-- 检查己方墓地·除外区是否存在至少1张满足 filter 条件的可选对象卡
	if chk==0 then return Duel.IsExistingTarget(c39114494.filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 向己方玩家发送选择提示信息：“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让己方从墓地·除外区选择1张满足条件的「肃声」卡设为连锁对象并取得该卡
	local tc=Duel.SelectTarget(tp,c39114494.filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp):GetFirst()
	if tc:IsLocation(LOCATION_GRAVE) then
		e:SetCategory(CATEGORY_TOHAND+CATEGORY_GRAVE_ACTION)
		-- 当对象卡在墓地时，设置 CATEGORY_LEAVE_GRAVE 操作信息（用于王家长眠之谷等检测）
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,tc,1,0,0)
	else
		e:SetCategory(CATEGORY_TOHAND)
	end
end
-- e2的Operation回调：确认对象卡仍与效果有联系后，将其加入己方手卡
function c39114494.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第1个对象卡
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	if tc then
		-- 将对象卡以效果原因加入己方手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- ②效果触发怪兽筛选函数：表侧表示且不是仪式怪兽
function c39114494.cfilter(c)
	return c:IsFaceup() and not c:IsType(TYPE_RITUAL)
end
-- e3/e4的Condition回调：检查本次召唤·特殊召唤成功的怪兽组中是否包含至少1只非仪式表侧怪兽
function c39114494.ricon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c39114494.cfilter,1,nil)
end
-- 仪式怪兽筛选函数：仪式怪兽、种族为龙族或战士族、且属性为光属性
function c39114494.rfilter(c,e,tp)
	return c:IsType(TYPE_RITUAL) and (c:IsRace(RACE_DRAGON) or c:IsRace(RACE_WARRIOR)) and c:IsAttribute(ATTRIBUTE_LIGHT)
end
-- e3/e4的Target回调：获取己方可用仪式素材并检查手卡是否存在可仪式召唤的目标怪兽，声明特殊召唤操作信息
function c39114494.ritg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取己方可用于仪式召唤的素材卡片组（手卡·场上及墓地仪式魔人等）
		local mg=Duel.GetRitualMaterial(tp)
		-- 检查己方手卡是否存在至少1只满足 rfilter 且在当前素材组 mg 下等级合计达到或超过自身等级（Greater）的仪式怪兽
		return Duel.IsExistingMatchingCard(aux.RitualUltimateFilter,tp,LOCATION_HAND,0,1,nil,c39114494.rfilter,e,tp,mg,nil,Card.GetLevel,"Greater")
	end
	-- 设置操作信息：预计从己方手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- e3/e4的Operation回调：允许取消重选素材流程，选择光属性战士族·龙族仪式怪兽并解放合计等级以上的素材，将其仪式召唤并赋予不会被战斗破坏的效果
function c39114494.riop(e,tp,eg,ep,ev,re,r,rp)
	::cancel::
	-- 获取己方可用于仪式召唤的素材卡片组
	local mg=Duel.GetRitualMaterial(tp)
	-- 向己方玩家发送选择提示信息：“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方从手卡选择1只满足条件且可完成仪式召唤的目标仪式怪兽
	local tg=Duel.SelectMatchingCard(tp,aux.RitualUltimateFilter,tp,LOCATION_HAND,0,1,1,nil,c39114494.rfilter,e,tp,mg,nil,Card.GetLevel,"Greater")
	local tc=tg:GetFirst()
	if tc then
		mg=mg:Filter(Card.IsCanBeRitualMaterial,tc,tc)
		if tc.mat_filter then
			mg=mg:Filter(tc.mat_filter,tc,tp)
		else
			mg:RemoveCard(tc)
		end
		-- 向己方玩家发送选择提示信息：“请选择要解放的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
		-- 设置额外子组校验闭包：防止选择超过所需等级总和（Greater）的无意义多余素材
		aux.GCheckAdditional=aux.RitualCheckAdditional(tc,tc:GetLevel(),"Greater")
		-- 让己方从可用素材中选择一组满足仪式召唤条件的子组，允许取消重选
		local mat=mg:SelectSubGroup(tp,aux.RitualCheck,true,1,tc:GetLevel(),tp,tc,tc:GetLevel(),"Greater")
		-- 清除全局子组额外校验闭包 aux.GCheckAdditional，避免影响后续操作
		aux.GCheckAdditional=nil
		if not mat then goto cancel end
		tc:SetMaterial(mat)
		local lv=mat:GetSum(Card.GetLevel)
		-- 解放选定的仪式素材卡片组（若为墓地仪式魔人等则改为除外）
		Duel.ReleaseRitualMaterial(mat)
		-- 中断当前处理，使解放素材与后续特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 分步将目标怪兽以仪式召唤方式表侧表示特殊召唤到己方场上（无视苏生限制）
		if Duel.SpecialSummonStep(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP) then
			-- 这个效果特殊召唤的怪兽不会被战斗破坏（注册不可被无效且带客户端提示的单卡永续效果）
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetDescription(aux.Stringid(39114494,3))  --"「肃声之祝福」效果适用中，不会被战斗破坏"
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
			-- 【确认静态缺陷 YGO302】e1 为 EFFECT_TYPE_SINGLE 效果却未设置 EFFECT_FLAG_SINGLE_RANGE，ocgcore effect.cpp:64 仅在带有 EFFECT_FLAG_SINGLE_RANGE 时才校验 SetRange，因此此行 SetRange(LOCATION_MZONE) 实际完全不生效（死代码）；因 e1 带有 RESET_EVENT+RESETS_STANDARD，离场或盖放时仍会自动重置，实战影响有限，但规范写法应补上 EFFECT_FLAG_SINGLE_RANGE 或删除此行
			e1:SetRange(LOCATION_MZONE)
			e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
			e1:SetValue(1)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			tc:CompleteProcedure()
		end
		-- 完成分步特殊召唤流程，触发召唤成功相关时点与后续处理
		Duel.SpecialSummonComplete()
	end
end
