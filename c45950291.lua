--RUM－アストラル・フォース
-- 效果：
-- ①：以自己场上1只阶级最高的超量怪兽为对象才能发动。和那只自己怪兽相同种族·属性而阶级高2阶的1只怪兽在作为对象的怪兽上面重叠当作超量召唤从额外卡组特殊召唤。
-- ②：这张卡在墓地存在的场合，自己抽卡阶段的抽卡前才能发动。这张卡加入手卡。这个效果发动的回合，自己不能进行通常抽卡，不能用「升阶魔法-星光之力」的效果以外把怪兽特殊召唤。
function c45950291.initial_effect(c)
	-- ①：以自己场上1只阶级最高的超量怪兽为对象才能发动。和那只自己怪兽相同种族·属性而阶级高2阶的1只怪兽在作为对象的怪兽上面重叠当作超量召唤从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c45950291.target)
	e1:SetOperation(c45950291.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合，自己抽卡阶段的抽卡前才能发动。这张卡加入手卡。这个效果发动的回合，自己不能进行通常抽卡，不能用「升阶魔法-星光之力」的效果以外把怪兽特殊召唤。（注意：其关联子函数 splimit 存在缺少 se 判空的真实缺陷，详见第91行注释）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(45950291,0))  --"加入手卡"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PREDRAW)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(c45950291.thcon)
	e2:SetCost(c45950291.thcost)
	e2:SetTarget(c45950291.thtg)
	e2:SetOperation(c45950291.thop)
	c:RegisterEffect(e2)
end
-- 过滤条件：检查场上表侧表示怪兽的阶级是否高于指定阶级 rk，用于判定目标怪兽是否为己方阶级最高
function c45950291.cfilter(c,rk)
	return c:IsFaceup() and c:GetRank()>rk
end
-- 过滤目标超量怪兽：要求表侧表示、属于超量怪兽、己方场上不存在更高阶级的怪兽、额外卡组存在满足条件的升阶目标，且满足必须作为超量素材的限制
function c45950291.filter1(c,e,tp)
	local rk=c:GetRank()
	return c:IsFaceup() and c:IsType(TYPE_XYZ)
		-- 确认己方场上不存在阶级比当前怪兽 rk 更高的表侧表示怪兽
		and not Duel.IsExistingMatchingCard(c45950291.cfilter,tp,LOCATION_MZONE,0,1,nil,rk)
		-- 确认额外卡组存在与目标怪兽同种族·同属性且阶级高2阶、并可合法超量召唤的怪兽
		and Duel.IsExistingMatchingCard(c45950291.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,c,rk+2,c:GetRace(),c:GetAttribute(),c:GetCode())
		-- 检查该怪兽是否满足 EFFECT_MUST_BE_XMATERIAL（必须成为超量素材）的限制
		and aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL)
end
-- 过滤额外卡组的升阶目标怪兽：排除「编号92 伪骸神龙 心地心龙」(6165656)的非「编号53 伪骸神 心地心」(48995978)升阶特例，要求阶级等于 rk、种族为 rc、属性为 att、可由 mc 作为超量素材特殊召唤且额外怪兽区/连接端有可用格子
function c45950291.filter2(c,e,tp,mc,rk,rc,att,code)
	if c:GetOriginalCode()==6165656 and code~=48995978 then return false end
	return c:IsRank(rk) and c:IsRace(rc) and c:IsAttribute(att) and mc:IsCanBeXyzMaterial(c)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
		-- 检查己方场上将 mc 移出后是否仍有可从额外卡组特殊召唤该怪兽 c 的可用怪兽区域
		and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- 效果①的目标处理函数：检查并选择己方场上1只满足条件的阶级最高的超量怪兽作为对象，并登记额外卡组特殊召唤的操作信息
function c45950291.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c45950291.filter1(chkc,e,tp) end
	-- 发动条件检查：确认己方怪兽区存在至少1只符合 filter1 条件的超量怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(c45950291.filter1,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向己方玩家发送选择效果对象的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让己方玩家选择己方场上1只符合 filter1 条件的超量怪兽作为效果对象
	Duel.SelectTarget(tp,c45950291.filter1,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 设置当前连锁的特殊召唤操作信息：预计从额外卡组特殊召唤1只怪兽到己方场上
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果①的处理函数：确认目标怪兽仍合法且满足素材限制后，从额外卡组选择1只满足条件的怪兽，将目标怪兽及其超量素材全部叠放至新怪兽下方并当作超量召唤特殊召唤
function c45950291.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的目标超量怪兽
	local tc=Duel.GetFirstTarget()
	-- 再次检查目标怪兽是否满足必须作为超量素材的限制，不满足则终止处理
	if not aux.MustMaterialCheck(tc,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	if tc:IsFacedown() or not tc:IsRelateToEffect(e) or tc:IsControler(1-tp) or tc:IsImmuneToEffect(e) then return end
	-- 向己方玩家发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从额外卡组选择1只与目标怪兽同种族·同属性且阶级高2阶的合法升阶怪兽
	local g=Duel.SelectMatchingCard(tp,c45950291.filter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,tc,tc:GetRank()+2,tc:GetRace(),tc:GetAttribute(),tc:GetCode())
	local sc=g:GetFirst()
	if sc then
		local mg=tc:GetOverlayGroup()
		if mg:GetCount()~=0 then
			-- 若目标怪兽原本持有超量素材，将这些超量素材全部叠放转移到新怪兽 sc 上
			Duel.Overlay(sc,mg)
		end
		sc:SetMaterial(Group.FromCards(tc))
		-- 将作为对象的原超量怪兽 tc 作为超量素材叠放到新怪兽 sc 下方
		Duel.Overlay(sc,Group.FromCards(tc))
		-- 以超量召唤方式将新怪兽 sc 在己方场上表侧表示特殊召唤
		Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
		sc:CompleteProcedure()
	end
end
-- 效果②的发动条件函数：仅在自己的回合触发
function c45950291.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认当前回合玩家是否为效果控制者 tp
	return tp==Duel.GetTurnPlayer()
end
-- 效果②的代价函数：检查本回合可进行通常抽卡且尚未进行过特殊召唤，并注册本回合禁止用「升阶魔法-星光之力」以外方式特招及放弃通常抽卡的誓约限制
function c45950291.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认己方本回合可以进行通常抽卡，且本回合特殊召唤次数为 0
	if chk==0 then return aux.IsPlayerCanNormalDraw(tp) and Duel.GetActivityCount(tp,ACTIVITY_SPSUMMON)==0 end
	local c=e:GetHandler()
	-- 不能用「升阶魔法-星光之力」的效果以外把怪兽特殊召唤。（缺陷：所引用的 splimit 回调缺少对 se 的判空保护，详见第91行）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c45950291.splimit)
	-- 将限制本回合特殊召唤的誓约效果 e1 注册给己方玩家 tp
	Duel.RegisterEffect(e1,tp)
	-- 这个效果发动的回合，自己不能进行通常抽卡，不能用「升阶魔法-星光之力」的效果以外把怪兽特殊召唤。（注：e2 注册代码 63060238 的全局誓约标记用于限制配合其他效果检测；splimit 回调存在缺少 se 判空的真实缺陷）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e2:SetCode(63060238)
	e2:SetTargetRange(1,0)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 将代码为 63060238 的誓约限制效果 e2 注册给己方玩家 tp
	Duel.RegisterEffect(e2,tp)
	-- 以誓约标志让己方玩家 tp 放弃本回合的通常抽卡
	aux.GiveUpNormalDraw(e,tp,EFFECT_FLAG_OATH)
end
-- 特殊召唤限制回调：仅允许卡号为 45950291（「升阶魔法-星光之力」）的效果进行特殊召唤（缺陷：未判空 se，详见第91行）
function c45950291.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- 【真实缺陷 / YGO389】EFFECT_CANNOT_SPECIAL_SUMMON 的 SetTarget 回调直接调用 se:GetHandler()，但未对第7参数 se 进行判空保护。在规则特招（无发动效果）或非连锁 IsPlayerCanSpecialSummon* 校验路径中 se 可能为 nil，会触发运行时报错（attempt to index a nil value）。按卡文「不能用『升阶魔法-星光之力』的效果以外把怪兽特殊召唤」，规则特招同样应被禁止，应改为：return not se or not se:GetHandler():IsCode(45950291)
	return not se:GetHandler():IsCode(45950291)
end
-- 效果②的目标函数：检查墓地的这张卡能否加入手卡，并登记回手的操作信息
function c45950291.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 设置当前连锁的回手操作信息：将效果发动卡自身（墓地的这张卡）加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- 效果②的处理函数：若这张卡仍与效果保持联系，则将其从墓地加入手卡并向对方展示确认
function c45950291.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡从墓地加入持有者的手卡
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 向对方玩家展示确认加入手卡的这张卡
		Duel.ConfirmCards(1-tp,c)
	end
end
